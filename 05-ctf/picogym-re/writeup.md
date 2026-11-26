# picoGym Reverse Engineering Challenges

## Challenge 1: Transformation

* **Category:** Reverse Engineering (Bitwise Operations & Unicode Encoding)

* **Objective:** Reverse a Python encoding one-liner that packed pairs of 8-bit ASCII characters into 16-bit Unicode characters inside the `enc` file to recover the original flag.

* **Pattern & Methodology:**
  Opening the downloaded `enc` file revealed a short string of unfamiliar Unicode characters (appearing as Chinese symbols). Alongside the file, the challenge provided the exact Python expression used to generate it:
  `''.join([chr((ord(flag[i]) << 8) + ord(flag[i + 1])) for i in range(0, len(flag), 2)])`
  To recover the flag, I needed to understand how the characters were combined and write the inverse bitwise logic.

1. **Analyzing the Encoding Algorithm:** Looking closely at the Python one-liner, I broke down what it does to the original flag:
   * `range(0, len(flag), 2)` iterates over the flag in pairs (2 characters at a time).
   * `ord(flag[i]) << 8` converts the first ASCII character to its 8-bit integer value and shifts it 8 bits to the left, moving it into the upper byte.
   * `+ ord(flag[i + 1])` places the second 8-bit ASCII character into the lower byte.
   * `chr(...)` converts the resulting 16-bit integer into a single Unicode character, which explains why the output looks like East Asian text.

2. **Verifying the Logic on the First Character:** Before automating the process, I tested my understanding on just the first character of `enc` by checking its hexadecimal value (`hex(ord(data[0]))`). The output was `0x6163`. Splitting this 16-bit value into two bytes gave `0x61` (`'a'`) and `0x63` (`'c'`), confirming the start of `academy{`.

3. **Reversing the Bitwise Operations:** To unpack each 16-bit character `d` back into its two original 8-bit ASCII characters, I applied the exact inverse operations:
   * **First character (upper 8 bits):** Shift right by 8 bits using `chr(ord(d) >> 8)`.
   * **Second character (lower 8 bits):** Isolate the lower 8 bits using a bitmask with `chr(ord(d) & 0xff)`.

4. **Automated Decoding (`solve.py`):** I wrote a short Python script (`solve.py`) that reads `enc` with `utf-8` encoding, loops through every character, extracts both original bytes using the reversed bitwise logic, and prints the complete flag.

* **Execution Evidence (Terminal Output):**

  ```powershell
  $ py -c "data = open('enc', encoding='utf-8').read(); print(hex(ord(data[0])))"
  0x6163

  $ py solve.py
  academy{16_bits_inst34d_of_8_790ba37e}
  ```

* **Solution:** Reversed the 16-bit Unicode packing algorithm in `solve.py` by splitting each character in `enc` into its upper and lower 8-bit ASCII bytes using right-shift (`>> 8`) and bitwise AND (`& 0xff`).

* **Flag:** `academy{16_bits_inst34d_of_8_790ba37e}`

---

## Challenge 2: FactCheck

* **Category:** Reverse Engineering (Static & Dynamic Analysis - C++ PIE Binary)

* **Objective:** Analyze a 64-bit C++ ELF binary that constructs a flag in memory without printing it, and extract the complete flag by combining Ghidra decompilation with dynamic debugging in GDB (`pwndbg`).

* **Pattern & Methodology:**
  Since no source code was provided, I approached the binary using a structured triage, static analysis, and dynamic analysis workflow.

1. **Initial Triage (`file`, `strings`, Execution):** I started by running `file bin`, which identified it as a 64-bit LSB PIE executable (`x86-64`), dynamically linked, and `not stripped`. Running `strings bin` revealed `bin.cpp`, C++ `std::string` symbols, and a partial flag prefix: `academy{wELF_d0N3_mate_`. After granting execution permissions (`chmod +x bin`) and running `./bin`, the program exited immediately with no output.

2. **Static Analysis (From `objdump` to Ghidra):** Disassembling `main` with `objdump` produced dense assembly due to C++ `std::string` overhead, making it difficult to follow the logic directly. To get a clearer picture, I imported `bin` into Ghidra and inspected the decompiled `main` function. The decompiled code showed that the program initializes `local_248` with `"academy{wELF_d0N3_mate_"` and initializes several other `std::string` variables with single characters. It then evaluates several `if` conditions, appends selected characters to `local_248` using `operator+=`, appends the closing `'}'`, destroys all local string objects (`~string`), and returns `0` without printing anything.

3. **Calculating the PIE Breakpoint Offset:** Rather than manually tracing every condition, I decided to let the binary build the flag at runtime and inspect `local_248` right after `'}'` is appended, and before the destructors erase it. In Ghidra's disassembly, the `CALL` to append `'}'` was at `00101944`, making the next instruction (`00101949`, `MOV EBX, 0x0`) the exact stopping point.
   Because `bin` is a PIE executable, Ghidra displays addresses relative to a default base of `0x00100000`, whereas GDB loads the binary at a different runtime base address. Since the binary is `not stripped`, I calculated the relative offset from the start of `main` (`0x1349`):
   `0x1949 - 0x1349 = 0x600`.
   This allowed me to set the breakpoint cleanly in GDB using `b *(main + (0x1949 - 0x1349))`.

4. **Dynamic Extraction in GDB (`pwndbg`):** From Ghidra's disassembly (`LEA RAX=>local_248, [RBP + -0x240]`), I saw that the `std::string` object `local_248` is stored on the stack at `$rbp - 0x240`. Because a C++ `std::string` stores a `char*` pointer to its character buffer in its first 8 bytes, I ran the program to the breakpoint and dereferenced that pointer using `x/s *(char**)($rbp - 0x240)`, which printed the complete flag directly from memory.

* **Execution Evidence (Terminal Output):**

  ```
  $ file bin
  bin: ELF 64-bit LSB pie executable, x86-64, version 1 (SYSV), dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2, BuildID[sha1]=77b0b1c4f8902d49b05c70b26102c9bb64d23dc2, for GNU/Linux 3.2.0, not stripped

  $ strings bin | grep academy
  academy{wELF_d0N3_mate_

  $ gdb ./bin
  pwndbg> b *(main + (0x1949 - 0x1349))
  Breakpoint 1 at 0x1949
  pwndbg> r
  ...
  pwndbg> x/s *(char**)($rbp - 0x240)
  0x55555556c040:	"academy{wELF_d0N3_mate_55bcc32a}"
  ```

* **Solution:** Decompiled the C++ PIE binary in Ghidra to locate where the flag string (`local_248` at `$rbp - 0x240`) finishes building, calculated its offset from `main` (`0x600`), broke right before the string destructors in GDB, and read the assembled flag directly from memory.

* **Flag:** `academy{wELF_d0N3_mate_55bcc32a}`

---

## Challenge 3: Classic Crackme 0x100

* **Category:** Reverse Engineering (Static Analysis & Algorithm Reversal)

* **Objective:** Reverse engineer a 64-bit C password-checking binary (`crackme100`) to recover the exact 50-character secret password and retrieve the flag from the remote service.

* **Pattern & Methodology:**
  Unlike `FactCheck`, this binary prompts for user input and validates it before printing the flag. My goal was to analyze the validation algorithm in Ghidra and write a Python script to invert it.

1. **Initial Triage (`file`, `strings`, Execution):** Running `file crackme100` showed a 64-bit ELF executable (`x86-64`), dynamically linked, compiled with `-fno-pie`, `with debug_info`, and `not stripped`. Running `strings crackme100` revealed the prompt `Enter the secret password: `, a hardcoded sample flag (`academy{sample_flag}`), and references to `memcmp` and `scanf`. Running `./crackme100` with test inputs printed `FAILED!`.

2. **Static Analysis in Ghidra:** Decompiling `main` in Ghidra gave very clean C code thanks to the included debug symbols. I observed that the program copies a 50-character target string (`"dhomvajazmxwwmiiuhpqctvzzsxxixjkmuproxkhdruonhytwl"`) into `output`, reads user input into `input`, transforms `input` inside a nested loop, and finally compares `input` against `output` using `memcmp`. Trying to pass `output` directly failed because the program encrypts `input` *before* the comparison.

3. **Understanding the Encryption Algorithm:** Breaking down the nested loop (`for (i = 0; i < 3; i++)` and `for (i_1 = 0; i_1 < 50; i_1++)`), I saw that it runs 3 identical encryption rounds over every character:

   * **Position-Based Shift:** For each index `i_1`, the bitwise operations using `0x55`, `0x33`, and `0xf` compute a `shift` value (a bitwise population count of `i_1 % 0xff`). Crucially, this `shift` depends **only on the character's index**, not on the character itself.

   * **Caesar-Style Shift (Modulo 26):** The program converts each lowercase letter to a `0–25` range (`input[i_1] - 0x61`), adds `shift`, wraps the result within the alphabet using modulo 26 (`0x1a`), and converts it back to ASCII (`+ 'a'`).

4. **Reversing the Algorithm (`solve.py`):** Because the forward encryption adds `shift` modulo 26 three times to turn the original password into `output`, I reversed the process in `solve.py` by starting from `output` and subtracting `shift` modulo 26 (`(val - shift) % 26`) for 3 rounds. Running `solve.py` produced the 50-character password: `delgsudrwgrnqdzwrbjhwkmntjolzlxvjojiiobvxilcevmeqc`.

5. **Verification (Local & Remote):** Testing the recovered password against `./crackme100` locally printed `SUCCESS! Here is your flag: academy{sample_flag}`. Submitting the same password to the remote instance via `nc` returned the real flag.

* **Execution Evidence (Terminal Output):**

  ```
  $ file crackme100
  crackme100: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2, BuildID[sha1]=82d3f6fc01a01a731daafa5e18dd521e69eb90c2, for GNU/Linux 3.2.0, with debug_info, not stripped

  $ ./crackme100
  Enter the secret password: delgsudrwgrnqdzwrbjhwkmntjolzlxvjojiiobvxilcevmeqc
  SUCCESS! Here is your flag: academy{sample_flag}

  $ nc chatelaine.cylabacademy.net 46121
  Enter the secret password: delgsudrwgrnqdzwrbjhwkmntjolzlxvjojiiobvxilcevmeqc
  SUCCESS! Here is your flag: academy{s0lv3_angry_symb0ls_08254898}
  ```

* **Solution:** Decompiled `crackme100` in Ghidra, identified the 3-round index-dependent Caesar shift cipher, and wrote `solve.py` to subtract the per-index shift modulo 26 three times from the hardcoded `output` string to recover the valid password.

* **Flag:** `academy{s0lv3_angry_symb0ls_08254898}`