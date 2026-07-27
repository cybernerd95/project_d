================================================================================
CREDENTIALS FILE TEMPLATE FOR SPACE-TRACK.ORG
================================================================================

FILENAME: credentials.txt
LOCATION: Same directory as main.m
LINES: Exactly 2 lines

INSTRUCTIONS:
1. Create a new text file
2. Name it: credentials.txt
3. Add these 2 lines:
   Line 1: your-email@example.com (your Space-Track username)
   Line 2: YourPassword123 (your Space-Track password)
4. Save in the SSA_Project directory
5. Do NOT commit to version control (add to .gitignore)

================================================================================
TEMPLATE
================================================================================

Replace the example values with your actual credentials:

---BEGIN credentials.txt---
your-email@university.edu
YourSecurePassword123
---END credentials.txt---

Note: 
- Line 1 MUST be your Space-Track email address (used as username)
- Line 2 MUST be your Space-Track password
- NO extra spaces or blank lines
- NO quotes around values
- Plain text only

================================================================================
EXAMPLE (DO NOT USE - CREATE YOUR OWN)
================================================================================

---BEGIN credentials.txt (EXAMPLE)---
john.smith@university.edu
SecurePass456!
---END credentials.txt (EXAMPLE)---

================================================================================
SECURITY NOTES
================================================================================

⚠️  IMPORTANT SECURITY CONSIDERATIONS:

1. NEVER SHARE THIS FILE
   - Only you should have access
   - Keep private and secure

2. NEVER COMMIT TO VERSION CONTROL
   - Add to .gitignore if using Git
   - Example .gitignore entry:
     credentials.txt
     *.txt
     .secrets/

3. NEVER EMAIL OR UPLOAD
   - Do not send to others
   - Do not upload to cloud storage
   - Do not share in chat or forums

4. CHANGE PASSWORD IF COMPROMISED
   - If file is exposed, change Space-Track password immediately
   - Update credentials.txt with new password
   - Delete old credentials.txt

5. BACKUP SECURELY
   - Keep backup in encrypted storage
   - Use password manager for passwords
   - Do not store in plain text elsewhere

================================================================================
HOW TO CREATE THE FILE (Different Methods)
================================================================================

METHOD 1: MATLAB EDITOR (Easiest)
──────────────────────────────
1. In MATLAB, click: New → Text File
2. Type your email on line 1
3. Type your password on line 2
4. Click: Save
5. Name: credentials.txt
6. Location: Your SSA_Project folder
7. Done!

METHOD 2: NOTEPAD (Windows)
──────────────────
1. Open Notepad
2. Type line 1: your-email@example.com
3. Press Enter
4. Type line 2: YourPassword123
5. File → Save As
6. Name: credentials.txt
7. Type: All Files
8. Location: Your SSA_Project folder
9. Save
10. Done!

METHOD 3: TEXTEDIT (Mac)
────────────────
1. Open TextEdit
2. Format → Make Plain Text
3. Type line 1: your-email@example.com
4. Press Enter
5. Type line 2: YourPassword123
6. File → Save
7. Name: credentials.txt
8. Format: Plain Text
9. Location: Your SSA_Project folder
10. Done!

METHOD 4: VIM (Linux/Command Line)
──────────────────────────────────
$ vim credentials.txt
[Type insert mode: i]
your-email@example.com
YourPassword123
[Type escape: ESC]
[Type save: :wq]
[Type enter: ENTER]

METHOD 5: ECHO COMMAND (Linux/Mac)
──────────────────────────────────
$ echo "your-email@example.com" > credentials.txt
$ echo "YourPassword123" >> credentials.txt

================================================================================
VERIFYING YOUR CREDENTIALS
================================================================================

AFTER CREATING credentials.txt:

1. Check file exists:
   In MATLAB: type credentials.txt
   
   Should show:
   your-email@example.com
   YourPassword123

2. Check format:
   - Exactly 2 lines
   - No blank lines
   - No extra spaces
   - Plain text (no formatting)

3. Check location:
   - Same directory as main.m
   - Type "ls" or "dir" to verify

4. Test authentication:
   In MATLAB:
   >> config = Config();
   >> [u,p,valid] = setupCredentials(config);
   
   Should display:
   [CRED] Credentials validated successfully

================================================================================
TROUBLESHOOTING CREDENTIALS
================================================================================

PROBLEM: "No credentials file found"
SOLUTION:
  - Create credentials.txt (follow instructions above)
  - Verify filename spelling (case-sensitive on Linux/Mac)
  - Verify location (same folder as main.m)
  - Verify file extension (.txt)

PROBLEM: "Invalid username or password"
SOLUTION:
  - Verify Space-Track email is correct
  - Test login at https://www.space-track.org/
  - Check for leading/trailing spaces in credentials.txt
  - Update password if changed on Space-Track
  - Make sure file is plain text (not .doc, .rtf, etc.)

PROBLEM: "Could not read credentials"
SOLUTION:
  - File might be corrupted
  - Delete and recreate credentials.txt
  - Check for encoding issues (should be UTF-8 or ASCII)
  - Verify file permissions (should be readable)

PROBLEM: "Connection refused"
SOLUTION:
  - Check internet connection
  - Verify Space-Track.org is accessible
  - Check if Space-Track is down (rare)
  - Try again after a few minutes

================================================================================
SPACE-TRACK ACCOUNT SETUP
================================================================================

STEP 1: REGISTER
1. Go to: https://www.space-track.org/
2. Click: "Create Account" (or "Register")
3. Enter: Email address (will be your username)
4. Enter: Password (make it strong)
5. Agree: Terms and conditions
6. Click: Register/Create Account
7. Check: Your email for verification link
8. Click: Verification link in email

STEP 2: VERIFY EMAIL
1. Check your inbox and spam folder
2. Click the verification link sent by Space-Track
3. Wait for confirmation
4. Try: Login at Space-Track.org

STEP 3: LOGIN TEST
1. Go to: https://www.space-track.org/
2. Enter: Your email address
3. Enter: Your password
4. Click: Login
5. Verify: You can access your account

STEP 4: CREATE CREDENTIALS.TXT
1. Once verified, create credentials.txt (instructions above)
2. Line 1: Your Space-Track email
3. Line 2: Your Space-Track password

STEP 5: READY TO RUN
1. Place credentials.txt in SSA_Project folder
2. Run MATLAB: main
3. System authenticates automatically

================================================================================
API ENDPOINTS ACCESSED
================================================================================

The system accesses Space-Track's public API:

Endpoint: https://www.space-track.org/api/query

Parameters:
- class: tle_latest (most recent TLE for each satellite)
- DECAY: null (active satellites only)
- format: json
- authentication: Basic HTTP (username/password)

Rate Limit: 120 requests per minute per user
Solution: Download all satellites in single request

Your account credentials:
- Email: Used as username for basic auth
- Password: Used for basic auth
- No API key needed (older API style)

Security:
- HTTPS/SSL encryption (secure connection)
- Basic auth over HTTPS (standard practice)
- No credentials stored on our servers (local only)

================================================================================
EXAMPLE credentials.txt FILE
================================================================================

Here's what a properly formatted file looks like:

FILE: credentials.txt (actual format)
───────────────────────────────────────
alice.johnson@mit.edu
MITRocket2024!
───────────────────────────────────────

NO QUOTES, NO EXTRA SPACES, EXACTLY 2 LINES

================================================================================
COMMON MISTAKES TO AVOID
================================================================================

❌ MISTAKE 1: Including quotes
  WRONG: "alice@example.com"
  RIGHT: alice@example.com

❌ MISTAKE 2: Extra spaces
  WRONG: alice@example.com  (with trailing spaces)
  RIGHT: alice@example.com

❌ MISTAKE 3: Three or more lines
  WRONG: alice@example.com
         [blank line]
         Password123
  RIGHT: alice@example.com
         Password123

❌ MISTAKE 4: Wrong filename
  WRONG: credential.txt (missing 's')
  RIGHT: credentials.txt

❌ MISTAKE 5: Wrong file type
  WRONG: credentials.doc (Word document)
  RIGHT: credentials.txt (plain text)

❌ MISTAKE 6: Wrong location
  WRONG: /home/user/Downloads/credentials.txt
  RIGHT: /home/user/MATLAB/SSA_Project/credentials.txt (same as main.m)

❌ MISTAKE 7: Storing old password
  WRONG: Using old password after changing on Space-Track
  RIGHT: Update credentials.txt with new password

================================================================================
RESETTING FORGOTTEN CREDENTIALS
================================================================================

IF YOU FORGET YOUR SPACE-TRACK PASSWORD:

1. Go to: https://www.space-track.org/
2. Click: "Forgot Password?"
3. Enter: Your email address
4. Check: Email for password reset link
5. Click: Reset link in email
6. Create: New password
7. Update: credentials.txt with new password

IF YOU FORGET YOUR EMAIL:
- Email is your Space-Track login username
- Check: Your account recovery email
- Or: Create new Space-Track account

================================================================================
SWITCHING CREDENTIALS
================================================================================

TO USE DIFFERENT SPACE-TRACK ACCOUNT:

1. Delete current credentials.txt (or rename as backup)
2. Create new credentials.txt
3. Line 1: New email address
4. Line 2: New password
5. Save in same location as main.m
6. Run: main (authenticates with new account)

MULTIPLE ACCOUNTS:
- System uses only one credentials.txt at a time
- Switch by replacing credentials.txt
- Or: Create separate SSA_Project folders (one per account)

================================================================================
SECURITY BEST PRACTICES
================================================================================

✅ DO:
  ✓ Keep credentials.txt private
  ✓ Change password periodically
  ✓ Use strong passwords (uppercase, lowercase, numbers, symbols)
  ✓ Use unique passwords (don't reuse from other accounts)
  ✓ Back up securely (encrypted storage)
  ✓ Delete after use if temporary

❌ DON'T:
  ✗ Share credentials.txt with anyone
  ✗ Email credentials to yourself
  ✗ Store in cloud storage (unless encrypted)
  ✗ Commit to version control (GitHub, GitLab, etc.)
  ✗ Use simple or common passwords
  ✗ Store plaintext in multiple locations
  ✗ Upload to public repositories

🔒 TOOLS THAT HELP:
  - .gitignore (prevents Git commits)
  - Password managers (secure storage)
  - Encrypted external drives
  - Two-factor authentication (on Space-Track if available)

================================================================================
FURTHER ASSISTANCE
================================================================================

FOR SPACE-TRACK ACCOUNT ISSUES:
- Email: support@space-track.org
- Website: https://www.space-track.org/
- Documentation: https://www.space-track.org/documentation.php

FOR SSA SYSTEM CREDENTIALS ISSUES:
- See: README.md Troubleshooting section
- Check: SSA_Results/SSA_log_*.txt for error details
- Review: QUICKSTART.md credentials setup

FOR SPACE-TRACK REGISTRATION ISSUES:
- Create account: https://www.space-track.org/ → Create Account
- Verify email: Check inbox and spam folder
- Reset password: https://www.space-track.org/ → Forgot Password

================================================================================

Ready to use Space-Track? Follow these instructions, create credentials.txt,
and run "main" in MATLAB. The system will handle authentication automatically!

Questions? See README.md or contact Space-Track support.

Good luck with your Space Situational Awareness System! 🛰️

================================================================================
