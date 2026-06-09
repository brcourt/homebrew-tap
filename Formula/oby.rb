class Oby < Formula
  desc "Live, per-agent activity feed for Claude Code"
  homepage "https://github.com/brcourt/oby"
  url "https://github.com/brcourt/oby/releases/download/v0.2.2/oby-0.2.2.tar.gz"
  sha256 "0b97360731e8a2ee66cdb03cf5e8f83f38eb3ed7fd381a8b5b97716adfaa9523"
  license "MIT"
  head "https://github.com/brcourt/oby.git", branch: "main"

  depends_on "rust" => :build

  def install
    # Build all three binaries from the workspace and stage them into the
    # Homebrew prefix. The `oby` binary is the wrapper-daemon; oby-hook is
    # invoked by Claude Code via ~/.claude/settings.json; oby-tee is spawned
    # inside the rewritten Bash command line at runtime.
    system "cargo", "install", "--no-track", "--locked", "--root", prefix, "--path", "crates/oby"
    system "cargo", "install", "--no-track", "--locked", "--root", prefix, "--path", "crates/oby-hook"
    system "cargo", "install", "--no-track", "--locked", "--root", prefix, "--path", "crates/oby-tee"
  end

  def caveats
    <<~EOS
      Next steps:
        1. Tell Claude Code about the hook:
             oby install
           This writes Pre/Post/Failure tool-use hooks (Bash, Read), a
           SubagentStop entry, and (v0.2+) hooks for the additional bash
           rewrite patterns to ~/.claude/settings.json.
        2. Launch claude inside the wrapper:
             oby claude
           Press Ctrl-G to toggle between claude and the activity feed.

      Plain `claude` (no wrapper) still works — oby-hook env-gates itself
      and no-ops outside a wrapped session.

      v0.2.2 adds configurable context windows for the [stdout-pre-grep] /
      [stdout-pre-head] / [stdout-pre-tail] chunks. Tune via env vars:
        OBS_GREP_BEFORE_LINES  OBS_GREP_AFTER_LINES
        OBS_HEAD_PEEK_LINES    OBS_TAIL_PEEK_LINES
      Each defaults to 3.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oby --version")
    assert_match version.to_s, shell_output("#{bin}/oby-hook --version")
    assert_match version.to_s, shell_output("#{bin}/oby-tee --version")
  end
end
