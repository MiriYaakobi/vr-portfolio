# Module 05: CTF Challenges & Writeups

This file serves as the main index for all Capture The Flag (CTF) challenges solved in Module 05, organized by platform and category. Each entry links directly to its detailed writeup and supporting files.

## 1. picoGym - Binary Exploitation (`picogym-binexp/`)

* **Full Writeup:** [`picogym-binexp/writeup.md`](./picogym-binexp/writeup.md)

* *Note:* The prerequisite challenge `format string 0` was completed earlier and is documented in [Module 03](../03-binexp-control-flow/writeup.md).

| \# | Challenge | Category / Topic | Folder | Writeup Link | 
| ----- | ----- | ----- | ----- | ----- | 
| 1 | **PIE TIME** | Defeating Mitigations (PIE / ASLR Bypass) | [`pie-time/`](./picogym-binexp/pie-time/) | [View Writeup](./picogym-binexp/writeup.md#challenge-1-pie-time) | 
| 2 | **heap 0** | Heap Buffer Overflow | [`heap-0/`](./picogym-binexp/heap-0/) | [View Writeup](./picogym-binexp/writeup.md#challenge-2-heap-0) | 
| 3 | **format string 1** | Format String Vulnerability (Stack Leak) | [`format-string-1/`](./picogym-binexp/format-string-1/) | [View Writeup](./picogym-binexp/writeup.md#challenge-3-format-string-1) | 

---

## 2. picoGym - Reverse Engineering (`picogym-re/`)

* **Full Writeup:** [`picogym-re/writeup.md`](./picogym-re/writeup.md)

| \# | Challenge | Category / Topic | Folder | Writeup Link | 
| ----- | ----- | ----- | ----- | ----- | 
| 1 | **Transformation** | Bitwise Operations & Unicode Encoding | [`transformation/`](./picogym-re/transformation/) | [View Writeup](./picogym-re/writeup.md#challenge-1-transformation) | 
| 2 | **FactCheck** | Static & Dynamic Analysis (C++ PIE Binary) | N/A (Ghidra / GDB) | [View Writeup](./picogym-re/writeup.md#challenge-2-factcheck) | 
| 3 | **Classic Crackme 0x100** | Static Analysis & Algorithm Reversal | [`classic-crackme-0x100/`](./picogym-re/classic-crackme-0x100/) | [View Writeup](./picogym-re/writeup.md#challenge-3-classic-crackme-0x100) | 

---

## 3. picoGym - Web Exploitation (`picogym-web/`)

* **Full Writeup:** [`picogym-web/writeup.md`](./picogym-web/writeup.md)

| \# | Challenge | Category / Topic | Folder | Writeup Link | 
| ----- | ----- | ----- | ----- | ----- | 
| 1 | **Cookies** | HTTP Cookies Manipulation & Enumeration | [`cookies/`](./picogym-web/cookies/) | [View Writeup](./picogym-web/writeup.md#challenge-1-cookies) | 
| 2 | **GET aHEAD** | HTTP Methods & Response Headers | N/A (`curl`) | [View Writeup](./picogym-web/writeup.md#challenge-2-get-ahead) | 
| 3 | **SQLiLite** | SQL Injection (Authentication Bypass) & HTML Inspection | N/A (Browser) | [View Writeup](./picogym-web/writeup.md#challenge-3-sqlilite) | 

---

## 4. pwn.college - BabyMem Series (`pwn-college-babymem/`)

* **Full Writeup:** [`pwn-college-babymem/writeup.md`](./pwn-college-babymem/writeup.md)

* *Note:* This series covers 5 curated pwn.college Memory Corruption challenges (Easy versions), each targeting a distinct exploitation technique: information leakage/stack layout, buffer overflows, integer/type-casting bugs, pointer corruption, and out-of-bounds array access.

| \# | Challenge | Category / Topic | Folder | Writeup Link | 
| ----- | ----- | ----- | ----- | ----- | 
| 1 | **Login Leakage (Easy)** | Memory Corruption (Stack Buffer Overflow) | N/A (CLI / Python) | [View Writeup](./pwn-college-babymem/writeup.md#challenge-1-login-leakage-easy) |