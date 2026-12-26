function FindProxyForURL(url, host) {
  if (host === "hslu.ch" || dnsDomainIs(host, ".hslu.ch")) {
    return "SOCKS5 127.0.0.1:1080";
  }
  return "DIRECT";
}
