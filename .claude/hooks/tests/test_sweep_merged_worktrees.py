import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


SWEEP = Path(__file__).parents[1] / "sweep-merged-worktrees.sh"

FAKE_GH = """#!/usr/bin/env bash
while [ $# -gt 0 ]; do
  if [ "$1" = "--head" ]; then cat "$MERGED_HEADS_DIR/$2" 2>/dev/null; exit 0; fi
  shift
done
"""

FAKE_GQ_COMPOSE = """#!/usr/bin/env bash
[ -e "$2" ] && state=present || state=gone
echo "$1 $(basename "$2") $state" >> "$STACK_CALLS"
"""


def process_start(pid):
    return Path("/proc/%d/stat" % pid).read_text().split()[21]


@unittest.skipUnless(sys.platform == "linux", "the sweep script needs flock and /proc")
class SweepMergedWorktreesTest(unittest.TestCase):
    def setUp(self):
        temp_dir = tempfile.TemporaryDirectory()
        self.addCleanup(temp_dir.cleanup)
        self.root = Path(temp_dir.name)
        self.repo = self.root / "repo"
        self.merged_heads = self.root / "merged-heads"
        self.stack_calls = self.root / "stack-calls"
        bin_dir = self.root / "bin"
        home = self.root / "home"
        for directory in (self.repo, self.merged_heads, bin_dir, home / ".claude" / "hooks"):
            directory.mkdir(parents=True)
        gh = bin_dir / "gh"
        gh.write_text(FAKE_GH)
        gh.chmod(0o755)
        self.env = {
            "PATH": "%s:%s" % (bin_dir, os.environ["PATH"]),
            "HOME": str(home),
            "GIT_CONFIG_GLOBAL": os.devnull,
            "GIT_CONFIG_SYSTEM": os.devnull,
            "GIT_AUTHOR_NAME": "t",
            "GIT_AUTHOR_EMAIL": "t@example.com",
            "GIT_COMMITTER_NAME": "t",
            "GIT_COMMITTER_EMAIL": "t@example.com",
            "MERGED_HEADS_DIR": str(self.merged_heads),
            "STACK_CALLS": str(self.stack_calls),
        }
        self.git(self.repo, "init", "-q", "-b", "main")
        self.commit(self.repo, "first")

    def git(self, cwd, *args):
        result = subprocess.run(
            ["git", *args], cwd=cwd, env=self.env, capture_output=True, text=True, check=True
        )
        return result.stdout.strip()

    def commit(self, cwd, name):
        (Path(cwd) / name).write_text(name)
        self.git(cwd, "add", name)
        self.git(cwd, "commit", "-q", "-m", name)
        return self.git(cwd, "rev-parse", "HEAD")

    def worktree(self, branch):
        path = self.root / ("wt-" + branch)
        self.git(self.repo, "worktree", "add", "-q", "-b", branch, str(path))
        return path

    def merged_worktree(self, branch):
        path = self.worktree(branch)
        self.mark_merged(branch, self.git(path, "rev-parse", "HEAD"))
        return path

    def mark_merged(self, branch, head):
        (self.merged_heads / branch).write_text(head + "\n")

    def sweep(self, *args):
        return subprocess.run(
            ["bash", str(SWEEP), str(self.repo), *args],
            env=self.env,
            capture_output=True,
            text=True,
            check=False,
        )

    def test_removes_a_clean_worktree_whose_pull_request_merged_and_keeps_its_branch(self):
        path = self.merged_worktree("done")

        self.sweep()

        self.assertFalse(path.exists())
        self.assertEqual(self.git(self.repo, "branch", "--list", "done").strip("* "), "done")

    def test_never_removes_the_main_checkout(self):
        self.mark_merged("main", self.git(self.repo, "rev-parse", "HEAD"))

        self.sweep()

        self.assertTrue((self.repo / "first").exists())

    def test_keeps_a_worktree_with_unsaved_work(self):
        path = self.merged_worktree("dirty")
        (path / "notes.txt").write_text("not committed")

        self.sweep()

        self.assertTrue((path / "notes.txt").exists())

    def test_keeps_a_worktree_whose_pull_request_has_not_merged(self):
        path = self.worktree("open")

        self.sweep()

        self.assertTrue(path.exists())

    def test_keeps_a_worktree_with_a_commit_made_after_the_merge(self):
        path = self.merged_worktree("moved-on")
        self.commit(path, "later")

        self.sweep()

        self.assertTrue(path.exists())

    def test_removes_a_worktree_that_is_behind_the_merged_head(self):
        behind = self.worktree("behind")
        self.git(self.repo, "branch", "ahead", "behind")
        ahead = self.root / "wt-ahead"
        self.git(self.repo, "worktree", "add", "-q", str(ahead), "ahead")
        self.mark_merged("behind", self.commit(ahead, "pushed-by-someone-else"))

        self.sweep()

        self.assertFalse(behind.exists())

    def test_keeps_a_detached_worktree(self):
        path = self.root / "wt-detached"
        self.git(self.repo, "worktree", "add", "-q", "--detach", str(path))

        self.sweep()

        self.assertTrue(path.exists())

    def test_keeps_a_worktree_a_person_locked(self):
        path = self.merged_worktree("held")
        self.git(self.repo, "worktree", "lock", "--reason", "agent waiting on answers", str(path))

        self.sweep()

        self.assertTrue(path.exists())

    def test_keeps_a_worktree_locked_by_a_running_claude_process(self):
        path = self.merged_worktree("live")
        pid = os.getpid()
        reason = "claude agent agent-live (pid %d start %s)" % (pid, process_start(pid))
        self.git(self.repo, "worktree", "lock", "--reason", reason, str(path))

        self.sweep()

        self.assertTrue(path.exists())

    def test_removes_a_worktree_whose_claude_process_is_gone(self):
        path = self.merged_worktree("stale")
        reason = "claude agent agent-stale (pid %d start 1)" % os.getpid()
        self.git(self.repo, "worktree", "lock", "--reason", reason, str(path))

        self.sweep()

        self.assertFalse(path.exists())

    def test_does_not_choose_a_worktree_git_cannot_read(self):
        path = self.merged_worktree("unreadable")
        (path / ".git").write_text("gitdir: /nonexistent\n")

        result = self.sweep("--dry-run")

        self.assertNotIn("remove wt-unreadable", result.stdout)
        self.assertIn("keep   wt-unreadable", result.stdout)

    def test_dry_run_names_the_worktree_and_leaves_it(self):
        path = self.merged_worktree("preview")

        result = self.sweep("--dry-run")

        self.assertIn("remove wt-preview [preview]", result.stdout)
        self.assertTrue(path.exists())

    def test_tears_the_stack_down_only_after_the_folder_is_gone(self):
        gq_compose = self.repo / "next" / "bin" / "gq-compose"
        gq_compose.parent.mkdir(parents=True)
        gq_compose.write_text(FAKE_GQ_COMPOSE)
        gq_compose.chmod(0o755)
        self.git(self.repo, "add", "next")
        self.git(self.repo, "commit", "-q", "-m", "stack wrapper")
        self.merged_worktree("stacked")
        kept = self.worktree("unmerged")

        self.sweep()

        self.assertEqual(self.stack_calls.read_text(), "destroy-path wt-stacked gone\n")
        self.assertTrue(kept.exists())


if __name__ == "__main__":
    unittest.main()
