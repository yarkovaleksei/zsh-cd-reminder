# Zsh CD Reminder Plugin
# Checks if a .cd-reminder file exists in a directory and prints its contents
# Supports multiple file names and custom file extensions

_zsh_cd_reminder() {
  # Array of filenames to check (customizable via ZSH_CD_REMINDER_FILES)
  local -a files_to_check
  files_to_check=(${=ZSH_CD_REMINDER_FILES:-.cd-reminder .cd-note .remember})

  # Maximum file size to display (in bytes) - prevent reading huge files
  local max_file_size=${ZSH_CD_REMINDER_MAX_SIZE:-8192}

  # Don't run if we're just changing to the same directory
  if [[ "$PWD" == "$OLDPWD" ]] && [[ -z "$ZSH_CD_REMINDER_ALWAYS" ]]; then
    return
  fi

  local current_dir="$PWD"
  local file_found=""

  # Debug output if enabled
  if [[ -n "$ZSH_CD_REMINDER_DEBUG" ]]; then
    echo "[cd-reminder] Debug: Starting in $current_dir"
    echo "[cd-reminder] Debug: Looking for files: ${files_to_check[@]}"
  fi

  # Search for files from current directory up to root
  while [[ -n "$current_dir" ]]; do
    if [[ -n "$ZSH_CD_REMINDER_DEBUG" ]]; then
      echo "[cd-reminder] Debug: Checking directory: $current_dir"
    fi

    for filename in "${files_to_check[@]}"; do
      local file_path="${current_dir}/${filename}"

      if [[ -f "$file_path" ]] && [[ -r "$file_path" ]]; then
        if [[ -n "$ZSH_CD_REMINDER_DEBUG" ]]; then
          echo "[cd-reminder] Debug: Found file: $file_path"
        fi

        # Check file size before reading (more portable approach)
        local file_size=0
        if [[ -n "$(command -v stat)" ]]; then
          # Try different stat formats
          file_size=$(stat -f%z "$file_path" 2>/dev/null || stat -c%s "$file_path" 2>/dev/null || echo 0)
        else
          # Fallback to wc if stat is not available
          file_size=$(wc -c < "$file_path" 2>/dev/null || echo 0)
        fi

        if [[ $file_size -eq 0 ]]; then
          # Empty file - skip
          if [[ -n "$ZSH_CD_REMINDER_DEBUG" ]]; then
            echo "[cd-reminder] Debug: Empty file, skipping"
          fi
          continue
        fi

        if [[ $file_size -gt $max_file_size ]]; then
          echo "[cd-reminder] File ${filename} is too large (${file_size} bytes > ${max_file_size} bytes limit)"
          file_found="skip"
          break 2
        fi

        # Check if file appears to be text (optional)
        if [[ -n "$ZSH_CD_REMINDER_CHECK_TEXT" ]] && [[ -n "$(command -v file)" ]]; then
          if ! file "$file_path" 2>/dev/null | grep -qi "text"; then
            echo "[cd-reminder] File ${filename} doesn't appear to be a text file"
            file_found="skip"
            break 2
          fi
        fi

        file_found="$file_path"
        break 2
      fi
    done

    # Move to parent directory
    # Check if we're at root
    if [[ "$current_dir" == "/" ]] || [[ "$current_dir" == "." ]] || [[ -z "$current_dir" ]]; then
      break
    fi

    # Go to parent directory
    current_dir="$(dirname "$current_dir")"
    if [[ -z "$current_dir" ]]; then
      current_dir="/"
    fi
  done

  # Display file contents if found
  if [[ -n "$file_found" ]] && [[ "$file_found" != "skip" ]]; then
    # Add visual separator and header
    if [[ -n "$ZSH_CD_REMINDER_NO_HEADER" ]]; then
      cat "$file_found"
    else
      echo ""
      echo "📝 CD Reminder: ${file_found}"
      echo "════════════════════════════════════════════════════════"
      cat "$file_found"
      echo "════════════════════════════════════════════════════════"
      echo ""
    fi
  elif [[ -n "$ZSH_CD_REMINDER_DEBUG" ]]; then
    echo "[cd-reminder] Debug: No reminder file found"
  fi
}

# Allow disabling the plugin
if [[ -z "$ZSH_CD_REMINDER_DISABLE" ]]; then
  autoload -U add-zsh-hook
  add-zsh-hook chpwd _zsh_cd_reminder

  # Run on shell startup (after a small delay to avoid startup clutter)
  if [[ -n "$ZSH_CD_REMINDER_STARTUP" ]]; then
    # Run after shell is fully initialized
    () {
      # Use precmd hook to run once after initialization
      function _zsh_cd_reminder_startup() {
        _zsh_cd_reminder
        # Remove this hook after first run
        add-zsh-hook -d precmd _zsh_cd_reminder_startup
      }
      add-zsh-hook precmd _zsh_cd_reminder_startup
    }
  fi
fi
