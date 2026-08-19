#!/usr/bin/env python3
"""Query Proton Mail Bridge IMAP for unread email count."""

import imaplib
import json
import sys
import os

def get_unread_count(email, password, host="127.0.0.1", port=1143):
    """Connect to Proton Mail Bridge IMAP and return unread count for INBOX."""
    try:
        conn = imaplib.IMAP4(host, port)
        conn.login(email, password)
        conn.select("INBOX", readonly=True)
        status, data = conn.search(None, "UNSEEN")
        conn.logout()
        if status == "OK":
            ids = data[0].split()
            return len(ids)
        return 0
    except imaplib.IMAP4.error as e:
        return {"error": f"IMAP error: {e}"}
    except ConnectionRefusedError:
        return {"error": "Bridge not running (connection refused)"}
    except OSError as e:
        return {"error": f"Connection error: {e}"}
    except Exception as e:
        return {"error": str(e)}

def main():
    # Read config from state file
    state_dir = os.path.expanduser("~/.local/state/omarchy/sollymay.protonmail")
    config_path = os.path.join(state_dir, "config.json")

    config = {}
    if os.path.exists(config_path):
        with open(config_path, "r") as f:
            config = json.load(f)

    email = config.get("email", "")
    password = config.get("password", "")
    host = config.get("imapHost", "127.0.0.1")
    port = config.get("imapPort", 1143)

    if not email or not password:
        print(json.dumps({"error": "Not configured"}))
        sys.exit(0)

    result = get_unread_count(email, password, host, port)
    if isinstance(result, dict):
        print(json.dumps(result))
    else:
        print(json.dumps({"count": result}))

if __name__ == "__main__":
    main()
