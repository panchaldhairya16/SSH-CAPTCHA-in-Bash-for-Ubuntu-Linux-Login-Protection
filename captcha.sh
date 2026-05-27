#!/bin/bash

# 1. Skip the CAPTCHA entirely for non-interactive automated tools (scp, rsync, sftp)
if [ -z "$SSH_TTY" ]; then
    if [ -n "$SSH_ORIGINAL_COMMAND" ]; then
        eval "$SSH_ORIGINAL_COMMAND"
    else
        exec /bin/bash
    fi
    exit 0
fi

# 2. Generate the math problem
NUM1=$((RANDOM % 10 + 1))
NUM2=$((RANDOM % 10 + 1))
CORRECT_ANSWER=$((NUM1 + NUM2))

echo ""
echo "========== SSH CAPTCHA =========="
echo "Prove you are human to log in."

# Prompt the user for the answer
read -p "What is $NUM1 + $NUM2? " USER_ANSWER

# 3. Check the answer
if [ "$USER_ANSWER" -eq "$CORRECT_ANSWER" ] 2>/dev/null; then
    echo "Success! Access Granted."
    echo "================================="
    echo ""

    # Safely check if the user wanted a specific command, otherwise spawn a true login bash shell
    if [ -n "$SSH_ORIGINAL_COMMAND" ]; then
        eval "$SSH_ORIGINAL_COMMAND"
    else
        # Explicitly use /bin/bash with login options to force terminal interaction
        exec /bin/bash --login
    fi
else
    echo "❌ Incorrect answer. Connection terminating."
    echo "================================="
    exit 1
fi
