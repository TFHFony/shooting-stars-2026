# Reference decoder for ZX0 v2 (forward, not classic); mirrors the Z80 decoder in src/unpack.asm
def decompress(data):
    out=bytearray(); p=0; bits=0; nb=0
    def bit():
        nonlocal p,bits,nb
        if nb==0: bits=data[p]; p+=1; nb=8
        nb-=1
        return (bits>>nb)&1
    def elias(first=None):
        v=1
        if first is not None:
            # the first data bit was already taken from the offset LSB: 1 = stop
            if first: return v
            v=(v<<1)|(bit()^1)
        while True:
            if bit(): return v
            v=(v<<1)|(bit()^1)
    last=1
    n=elias(); out+=data[p:p+n]; p+=n          # literals
    newoff=bit()                              # 1 = new offset, 0 = copy from the last offset
    while True:
        if newoff:
            msb=elias()
            if msb==256: break
            lsb=data[p]; p+=1
            last=(msb<<7)-(lsb>>1)
            n=elias(first=lsb&1)+1
        else:
            n=elias()
        for _ in range(n): out.append(out[-last])
        if bit():                             # after a copy: 1 = new offset
            newoff=1
        else:                                 # 0 = literals, then a selector bit
            n=elias(); out+=data[p:p+n]; p+=n
            newoff=bit()
    return bytes(out)
