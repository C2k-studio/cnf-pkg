import socket,os,time
path=os.environ.get('FAKE_SOCK', os.environ.get('TMPDIR','/tmp')+'/fakewifi.sock')
try: os.unlink(path)
except OSError: pass
srv=socket.socket(socket.AF_UNIX,socket.SOCK_STREAM); srv.bind(path); srv.listen(5); srv.settimeout(40)
nets=[("HomeNet","aa:bb:cc:00:11:22",-48,2437,"[WPA2-PSK-CCMP][ESS]"),("CafeFree","aa:bb:cc:00:11:33",-71,2412,"[ESS]"),("Hotspot-Pixel","aa:bb:cc:00:11:44",-60,5180,"[WPA3-SAE][ESS]"),("FarAway","aa:bb:cc:00:11:55",-88,2462,"[WPA2-PSK-CCMP][ESS]")]
t0=time.time()
while time.time()-t0<40:
    try: c,_=srv.accept()
    except socket.timeout: break
    d=b''
    while True:
        x=c.recv(4096)
        if not x: break
        d+=x
    words=d.split(b'\0')
    if os.environ.get('FAKE_LOG'):
        open(os.environ['FAKE_LOG'],'a').write(repr(words)+'\n')
    if words[0]==b'wifi':
        extra=[("NewAfter5s","aa:bb:cc:00:11:66",-55,5240,"[WPA2-PSK-CCMP][ESS]")] if time.time()-t0>5 else []
        c.sendall(('0'+''.join('|'.join(map(str,n))+'\n' for n in nets+extra)).encode())
    elif words[0]==b'heading':
        c.sendall(('0'+str(int((time.time()-t0)*40)%360)).encode())             # a phone that turns round slowly
    elif words[0]==b'bluetooth':
        time.sleep(float(os.environ.get('FAKE_BT_DELAY','0')))                # a real scan of the app takes about 4 s
        try: c.sendall(b'0Headset|11:22:33:44:55:66|-52|paired\n(no name)|11:22:33:44:55:77|-80|ble\n')
        except OSError: pass
    else: c.sendall(b'0ok')
    c.close()
