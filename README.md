# zsh-cd-reminder

Checks if a .cd-reminder file exists in a directory and prints its contents.

Supports multiple file names and custom file extensions.

## Installation

Clone this repo into `~/.oh-my-zsh/custom/plugins` (or wherever your plugins are configured to live)
```bash
git clone https://github.com/yarkovaleksei/zsh-cd-reminder ~/.oh-my-zsh/custom/plugins/zsh-cd-reminder
```

Update the plugins config in your `~/.zshrc` file to include `zsh-cd-reminder`:
```bash
plugins=(zsh-cd-reminder)
```

## Setup

You can configure the plugin via environment variables in your `.zshrc` before initializing the plugins:
```bash
# Which files to look for (space-separated)
export ZSH_CD_REMINDER_FILES=".cd-reminder .note .remember"

# Maximum file size in bytes
export ZSH_CD_REMINDER_MAX_SIZE=16384

# Always show, even when changing to the same directory
export ZSH_CD_REMINDER_ALWAYS=1

# Check if file is text
export ZSH_CD_REMINDER_CHECK_TEXT=1

# Run on shell startup
export ZSH_CD_REMINDER_STARTUP=1

# Don't show header
# export ZSH_CD_REMINDER_NO_HEADER=1

# Disable plugin
# export ZSH_CD_REMINDER_DISABLE=1

# Enable debug mode
# export ZSH_CD_REMINDER_DEBUG=1
```

## Usage

Create a `.cd-reminder` file in your project directory:
```bash
echo "Don't forget to run the tests: npm test" > .cd-reminder
echo "And check the linter: npm run lint" >> .cd-reminder
```

Now, every time you enter this directory or any child directory, you'll see a reminder!
