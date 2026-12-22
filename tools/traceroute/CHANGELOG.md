# traceroute changelog

## 0.1.0
* **Added:** the first release: `traceroute HOST [-m HOPS] [-q N] [-w SEC] [-p PORT]`. UDP probes with a growing TTL; the answers of the routers (ICMP time exceeded) and of the host (port unreachable) are read from the error queue of the socket (IP_RECVERR, recvmsg with MSG_ERRQUEUE): no root, no raw socket (measured on this phone with Python first: the hops of 8.8.8.8 answer). IPv4, Linux and Android. Exit 0 the host was reached, 1 not reached or the name not found, 2 wrong words. Test: loopback (`test.sh`).
