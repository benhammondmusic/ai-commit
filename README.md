# ai-commit 🤖

AI-powered git commit message generator that creates concise, conventional commit messages from your staged changes using OpenAI's API.

## Features

- 🤖 Generates conventional commit messages automatically
- 💾 Caches messages to avoid redundant API calls
- ⚡ Fast and simple to use
- 🎯 Follows conventional commit format (feat, fix, docs, etc.)
- 💬 Interactive confirmation before committing

## Prerequisites

- `git`
- `curl`
- `jq` (for JSON parsing)
- OpenAI API key (works even with a free-tier account)

## Installation

1. Clone this repository:

```bash
git clone https://github.com/yourusername/ai-commit.git
cd ai-commit
```

1. Make the script executable:

```bash
chmod +x ai-commit.sh
```

1. Create a symlink to your `~/bin` directory (or anywhere in your PATH):

```bash
ln -s $(pwd)/ai-commit.sh ~/bin/ai-commit
```

1. Set your OpenAI API key:

```bash
export OPENAI_API_KEY="your-api-key-here"
```

Add this to your `~/.bashrc` or `~/.zshrc` to make it permanent:

```bash
echo 'export OPENAI_API_KEY="your-api-key-here"' >> ~/.bashrc
```

## Usage

1. Stage your changes as usual:

```bash
git add <files>
```

1. Run the ai-commit command:

```bash
ai-commit
```

1. Review the generated commit message and confirm (y/n)

That's it! The script will:

- Analyze your staged changes
- Generate a conventional commit message
- Cache the result (in case you want to retry)
- Commit with the message if you approve

## How It Works

The script:

1. Checks for staged changes in your git repository
2. Sends the diff to OpenAI's API (gpt-4o-mini model)
3. Receives a conventional commit message
4. Caches the message based on the diff hash
5. Prompts you to confirm before committing

### Caching

Messages are cached per-repository in `/tmp/` to avoid redundant API calls. The cache is:

- Automatically cleared after a successful commit
- Cleared if you reject a generated message
- Tied to the specific diff, so it regenerates if changes are modified

## Configuration

You can modify the script to customize:

- **Model**: Change `gpt-4o-mini` to another OpenAI model
- **Temperature**: Adjust creativity (currently 0.7)
- **Max tokens**: Change response length limit (currently 100)
- **Commit format**: Modify the system prompt to match your preferences

## Examples

```bash
$ git add src/feature.js
$ ai-commit

Generating commit message from staged changes...
Calling API to generate message...

Generated commit message:
------------------------
feat(feature): add user authentication logic
------------------------

Use this commit message? (y/n): y
Committed!
```

## License

MIT

## Contributing

Issues and pull requests are welcome! Feel free to improve the script or add new features.

## Troubleshooting

> "No staged changes found"

- Make sure you've staged files with `git add` first

> API errors

- Verify your OpenAI API key is set correctly
- Check your API quota and billing status

> jq not found

- Install jq: `brew install jq` (macOS) or `apt-get install jq` (Linux)

## Credits

Created to make git commits faster and more consistent using AI. benhammondmusic.tech
