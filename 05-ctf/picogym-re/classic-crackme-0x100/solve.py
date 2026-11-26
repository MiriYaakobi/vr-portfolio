# The target encrypted string hardcoded in the binary
output = "dhomvajazmxwwmiiuhpqctvzzsxxixjkmuproxkhdruonhytwl"
chars = list(output)

# The binary runs the encryption loop 3 times, so we reverse it 3 times
for i in range(3):
    for j in range(len(chars)):
        # Calculate the shift value for index j using the exact bitwise logic from Ghidra
        # This shift depends only on the character's position, not the character itself
        u = ((j % 0xff) >> 1 & 0x55) + ((j % 0xff) & 0x55)
        u = ((u >> 2) & 0x33) + (u & 0x33)
        shift = (u >> 4) + (u & 0xf)

        # Convert the letter to a 0-25 range, subtract the shift (mod 26) to reverse the addition,
        # and convert the result back to a lowercase ASCII letter
        val = ord(chars[j]) - ord('a')
        orig_val = (val - shift) % 26
        chars[j] = chr(orig_val + ord('a'))

password = "".join(chars)
print(password)