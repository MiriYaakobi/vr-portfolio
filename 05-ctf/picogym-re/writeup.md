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