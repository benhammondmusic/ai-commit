#!/bin/bash

# Set your OpenAI API key here or export it in your shell
OPENAI_API_KEY="${OPENAI_API_KEY:-your_api_key_here}"

# Cache file location
CACHE_FILE="/tmp/ai-commit-cache-$(git rev-parse --show-toplevel 2>/dev/null | md5sum | cut -d' ' -f1).txt"

# Function to clear cache
clear_cache() {
    rm -f "$CACHE_FILE"
}

# Check if there are staged changes
if ! git diff --cached --quiet; then
    echo "Generating commit message from staged changes..."

    # Get the staged diff (including new files)
    DIFF=$(git diff --cached --diff-algorithm=default)

    # If diff is empty, try getting status of new files
    if [ -z "$DIFF" ]; then
        DIFF=$(git diff --cached --no-color)
    fi

    # Check if cache exists and is valid for current diff
    DIFF_HASH=$(echo "$DIFF" | md5sum | cut -d' ' -f1)

    if [ -f "$CACHE_FILE" ]; then
        CACHED_HASH=$(head -n 1 "$CACHE_FILE")
        if [ "$DIFF_HASH" = "$CACHED_HASH" ]; then
            echo "Using cached commit message..."
            COMMIT_MSG=$(tail -n +2 "$CACHE_FILE")
        fi
    fi

    # If no valid cache, generate new message
    if [ -z "$COMMIT_MSG" ]; then
        echo "Calling API to generate message..."

        # Create the JSON payload
        JSON_PAYLOAD=$(jq -n \
          --arg diff "$DIFF" \
          '{
            "model": "gpt-4o-mini",
            "messages": [
              {
                "role": "system",
                "content": "You are a helpful assistant that generates concise conventional commit messages. Only return the commit message, nothing else."
              },
              {
                "role": "user",
                "content": ("Generate a conventional commit message for the following git diff. Use the format: type(scope): description. Types can be: feat, fix, docs, style, refactor, test, chore. Keep it concise and under 72 characters for the first line.\n\nDiff:\n" + $diff)
              }
            ],
            "temperature": 0.7,
            "max_tokens": 100
          }')

        # Make API call to OpenAI
        RESPONSE=$(curl -s https://api.openai.com/v1/chat/completions \
          -H "Content-Type: application/json" \
          -H "Authorization: Bearer ${OPENAI_API_KEY}" \
          -d "$JSON_PAYLOAD")

        # Extract commit message from response using jq
        if command -v jq &> /dev/null; then
            COMMIT_MSG=$(echo "$RESPONSE" | jq -r '.choices[0].message.content')
        else
            # Fallback without jq
            COMMIT_MSG=$(echo "$RESPONSE" | sed -n 's/.*"content":"\([^"]*\)".*/\1/p' | sed 's/\\n/\n/g')
        fi

        # Cache the message with diff hash
        echo "$DIFF_HASH" > "$CACHE_FILE"
        echo "$COMMIT_MSG" >> "$CACHE_FILE"
    fi

    # Display the generated message
    echo ""
    echo "Generated commit message:"
    echo "------------------------"
    echo "$COMMIT_MSG"
    echo "------------------------"
    echo ""

    # Ask user to confirm
    read -p "Use this commit message? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # Execute git commit directly (will appear in history)
        if git commit -m "$COMMIT_MSG"; then
            echo "Committed!"
            # Clear cache only on successful commit
            clear_cache
        else
            echo "Commit failed (possibly due to pre-commit hooks)."
            echo "Cache preserved - run 'ai-commit' again to retry with same message."
        fi
    else
        echo "Commit cancelled."
        # Clear cache if user rejected the message
        clear_cache
    fi
else
    echo "No staged changes found. Stage changes with 'git add' first."
fi