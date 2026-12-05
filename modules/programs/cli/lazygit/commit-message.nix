{
  den.aspects = {
    programs.cli.provides.lazygit.homeManager =
      {
        lib,
        pkgs,
        ...
      }:
      {
        programs.lazygit = {
          settings = {
            customCommands = [
              {
                key = "<c-g>";
                context = "files";
                description = "AI generate commit message";
                output = "terminal";
                command =
                  let
                    lazygit-ai-commit = pkgs.writeShellApplication {
                      name = "lazygit-ai-commit";
                      runtimeInputs = with pkgs; [
                        curl
                        jq
                        git
                        coreutils
                      ];
                      text = ''
                        PROVIDER="''${LAZYGIT_COMMIT_PROVIDER:-ollama}"
                        API_KEY=""
                        case "$PROVIDER" in
                          ollama)
                            MODEL="''${LAZYGIT_COMMIT_MODEL:-''${OLLAMA_COMMIT_MODEL:-qwen3.5:9b}}"
                            BASE_URL="''${OLLAMA_HOST:-http://localhost:11434}"
                            URL="''${BASE_URL%/}/api/generate"
                            ;;
                          gemini)
                            MODEL="''${LAZYGIT_COMMIT_MODEL:-gemini-3.5-flash-lite}"
                            URL="https://generativelanguage.googleapis.com/v1beta/openai/chat/completions"
                            API_KEY="''${GEMINI_API_KEY:-}"
                            if [[ -z "$API_KEY" ]]; then
                              echo "Gemini API key missing. Export GEMINI_API_KEY before starting LazyGit." >&2
                              exit 1
                            fi
                            ;;
                          openai)
                            BASE_URL="''${LAZYGIT_COMMIT_BASE_URL:-https://api.openai.com/v1}"
                            URL="''${BASE_URL%/}/chat/completions"
                            API_KEY="''${LAZYGIT_COMMIT_API_KEY:-}"
                            if [[ "''${BASE_URL%/}" == https://api.openai.com/v1 ]]; then
                              MODEL="''${LAZYGIT_COMMIT_MODEL:-gpt-4.1-mini}"
                              API_KEY="''${API_KEY:-''${OPENAI_API_KEY:-}}"
                              if [[ -z "$API_KEY" ]]; then
                                echo "OpenAI API key missing. Set OPENAI_API_KEY or LAZYGIT_COMMIT_API_KEY." >&2
                                exit 1
                              fi
                            else
                              MODEL="''${LAZYGIT_COMMIT_MODEL:?Set LAZYGIT_COMMIT_MODEL for this endpoint}"
                            fi
                            ;;
                          *)
                            echo "Unknown commit message provider: $PROVIDER. Use ollama, gemini, or openai." >&2
                            exit 1
                            ;;
                        esac

                        # 检查是否有暂存区改动
                        DIFF=$(git diff --cached -- . ':!*.lock' ':!*package-lock.json' ':!*pnpm-lock.yaml' ':!*yarn.lock' ':!*flake.lock')
                        if [ -z "$DIFF" ]; then
                            echo "没有已暂存（staged）的改动，请先在 lazygit 中用 Space 暂存文件。" >&2
                            exit 1
                        fi

                        # 防止超大 diff 把上下文撑爆（按需调整字符上限）
                        DIFF_TRIMMED=$(head -c 16000 <<< "$DIFF")

                        PROMPT=$(
                        cat <<'EOF'
                        You are a git commit message generator.
                        Analyze the staged git diff and write a concise Conventional Commits message.

                        Type selection rules (choose the most accurate one):
                        - feat: adding new functionality, new options/features, or new workflows (even in config or scripts).
                        - fix: fixing a bug, error, crash, or broken behavior.
                        - refactor: restructuring code or configuration without changing external behavior or adding features.
                        - chore: maintenance, dependencies, formatting, or minor tweaks with no functional change.
                        - docs: documentation or comments only.

                        Formatting rules:
                        - Output ONLY the commit message text. Do NOT wrap in markdown code blocks or backticks.
                        - First line: <type>(<scope>): <concise summary in imperative mood>, ideally <= 72 characters.
                        - Describe the actual purpose/effect (e.g. "disable thinking and cap output tokens..."), not just "add options".
                        - Add a blank line followed by short bullet points ONLY if there are multiple distinct changes.

                        Staged diff:
                        EOF
                        )
                        PROMPT="$PROMPT"$'\n'"$DIFF_TRIMMED"

                        if [[ "$PROVIDER" == ollama ]]; then
                          PAYLOAD=$(jq -n --arg model "$MODEL" --arg prompt "$PROMPT" '{
                            model: $model,
                            prompt: $prompt,
                            stream: false,
                            think: false,
                            options: { temperature: 0.2, num_predict: 120 }
                          }')
                        else
                          PAYLOAD=$(jq -n --arg model "$MODEL" --arg prompt "$PROMPT" '{
                            model: $model,
                            messages: [{ role: "user", content: $prompt }],
                            stream: false
                          }')
                        fi

                        # Pass the authorization header on stdin to keep the key out of curl's arguments.
                        if ! RESPONSE=$(
                          if [[ -n "$API_KEY" ]]; then
                            printf 'Authorization: Bearer %s\n' "$API_KEY"
                          fi | curl --silent --show-error --fail --connect-timeout 10 --max-time 90 \
                            --header @- --header 'Content-Type: application/json' \
                            --data-binary "$PAYLOAD" --url "$URL"
                        ); then
                          printf 'Commit message request failed (%s).\n' "$PROVIDER" >&2
                          exit 1
                        fi

                        MSG=$(jq -r '
                          (.response // .choices[0].message.content // empty)
                          | gsub("^```[a-zA-Z]*\\n?|\\n?```$"; "")
                          | gsub("^\\s+|\\s+$"; "")
                        ' <<< "$RESPONSE")

                        if [ -z "$MSG" ]; then
                            printf '%s 未返回有效的 commit message。\n' "$PROVIDER" >&2
                            exit 1
                        fi

                        TMP_MSG=$(mktemp)
                        trap 'rm -f "$TMP_MSG"' EXIT
                        printf "%s\n" "$MSG" >"$TMP_MSG"

                        git commit -e -F "$TMP_MSG"

                      '';
                    };
                  in
                  "${lib.getExe lazygit-ai-commit}";
              }
            ];
          };
        };
      };

  };
}
