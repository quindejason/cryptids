import sys,zlib,struct,math
n=256; rows=b''
for y in range(n):
    r_=bytearray([0])
    for x in range(n):
        r=math.hypot(x-n/2+.5,y-n/2+.5)/(n/2); q=max(0,1-r)
        a=(q**2.2*.55+math.exp(-(r/.16)**2)*.45)*min(1,q/.25)
        r_+=bytes([255,255,255,min(255,int(a*255))])
    rows+=bytes(r_)
c=lambda t,d: struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
open(sys.argv[1],'wb').write(b'\x89PNG\r\n\x1a\n'+c(b'IHDR',struct.pack('>IIBBBBB',n,n,8,6,0,0,0))+c(b'IDAT',zlib.compress(rows,9))+c(b'IEND',b''))
