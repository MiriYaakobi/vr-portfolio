data = open('enc', encoding='utf-8').read()
flag = ""
for d in data:
    flag += chr(ord(d) >> 8)
    flag += chr(ord(d) & 0xff)

print(flag)