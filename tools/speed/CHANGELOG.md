# speed changelog

## 0.1.0
* **Added:** the first release (the name `speed` is a proposal of window C): `speed serve [-p PORT] [-1]` and `speed test [-r] [-t SEC] HOST[:PORT]`: a TCP stream of 1 to 60 seconds, up to the server or down (-r), the result in Mbit/s. Test: loopback, both ways, the bytes the client sent equal the bytes the server counted.
