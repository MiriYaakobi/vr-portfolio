# pwn.college - BabyMem Memory Corruption Challenges

## Challenge 1: Login Leakage (Easy)

* **Category:** Memory Corruption (Stack Buffer Overflow)

* **Objective:** Exploit a stack-based buffer overflow in a password-checking binary to overwrite a randomly generated password stored further up the stack, forcing the comparison to succeed without ever knowing the real password.

* **Pattern & Methodology:**
  The challenge printed a stack frame breakdown before execution: the input buffer starts partway through a 65-byte stack region, and the random password is stored 687 bytes after the start of that buffer, with the stack canary disabled. My goal was to confirm this layout, identify how the comparison worked, and craft a payload that overwrites the password without knowing its value in advance.

1. **Confirming the Stack Frame Layout:** The challenge reported the stack pointer and base pointer addresses and stated that the frame held 768 bytes. Subtracting the two addresses myself gave only 752 bytes, so I worked out the missing 16 bytes: the saved base pointer (8 bytes) and the saved return address (8 bytes) sit above the frame itself, so 752 + 8 + 8 = 768. This confirmed that I understood the full frame before touching the exploit.

2. **Identifying the Comparison Function:** Since the challenge reads input into a buffer and compares it against a value stored later in memory, I suspected it used a C string function such as `strcmp`, which stops comparing as soon as it hits a null byte (`\x00`), rather than a fixed-length comparison like `memcmp`. I also confirmed the exact offset: subtracting the input buffer's address from the password's address gave `0x2af`, which is 687 in decimal.

3. **First Attempt and Why a Plain Fill Can Never Work:** I first sent 687 bytes of `'A'` (`(python3 -c 'print(687); print("A" * 687, end="")'; cat) | /challenge/login-leakage-easy`) to fill the input buffer right up to the password. The password stayed random and the check failed. This confirmed the offset, but it was not a solution. Extending the fill to 695 bytes does not fix this either: `strcmp` has no concept of where one buffer ends and the next begins, so with no null byte separating the two, it reads straight through the password into whatever comes after. My input string is always 687 bytes longer than the password string, so the two can never compare as equal, no matter how many `'A'` bytes I send.

4. **The Working Idea:** Instead of matching the strings' content, I made both of them *end immediately*. A null byte (`\x00`) at offset 0 makes `strcmp` read my input as an empty string (`""`), and a second null byte at offset 687 overwrites the password's first byte, making it empty too. Two empty strings always compare as equal. Since offsets are zero-based, offset 687 is the buffer's 688th byte, so the full payload is `\x00` (offset 0) + 686 filler `'A'` bytes (just to bridge the distance) + `\x00` (offset 687), 688 bytes in total.

* **Execution Evidence (Terminal Output):**

  ```
  $ (python3 -c 'print(688); print("\x00" + "A" * 686 + "\x00", end="")'; cat) | /challenge/login-leakage-easy

  The program's memory status:
  the input buffer starts at 0x7ffca5af4280
  the password buffer starts at 0x7ffca5af452f

  Checking Password...
  Password check passed!
  You win! Here is your flag:
  pwn.college{A-GaEbr8dY-WebJjQuKy94xJ8mz.0FM4cDOxwiN2kTMzIzW}
  ```

* **Solution:** Calculated the 687-byte offset between the input buffer and the password buffer, then exploited the fact that the comparison used `strcmp` (which stops at the first null byte) by sending a payload with `\x00` at offset 0 and at offset 687, forcing both strings to be read as empty and therefore equal.

* **Flag:** `pwn.college{A-GaEbr8dY-WebJjQuKy94xJ8mz.0FM4cDOxwiN2kTMzIzW}`
