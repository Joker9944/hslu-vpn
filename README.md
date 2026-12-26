# hslu-vpn

Runs the Ivanti Secure Access client for the HSLU VPN in an Ubuntu container and exposes the tunnel as a SOCKS5 proxy on `127.0.0.1:1080`. Routes and DNS stay inside the container; only traffic sent through the proxy uses the VPN.

## Requirements

- Rootless podman
- A Wayland or X11 session for the login window
- The Ivanti `.deb` from the HSLU software portal. It is not redistributable and stays out of git.

## Usage

```sh
./hslu-vpn build path/to/ps-pulse-linux-*-installer.deb   # build the image
./hslu-vpn                                                # start client and proxy
./hslu-vpn stop                                           # stop everything
```

In the client, add a connection to `https://vpn.hslu.ch/` and connect.

Closing the window only minimizes it, so quit with Ctrl+C in the launching terminal or with `./hslu-vpn stop`.

Set `HSLU_VPN_PORT` to publish the proxy on a different port.

Connections and login cookies persist in the podman volumes `hslu-vpn-state` and `hslu-vpn-home`.

## Browser

`proxy.pac` routes `*.hslu.ch` through the proxy and everything else directly. In LibreWolf/Firefox, go to Settings → Network Settings, set _Automatic proxy configuration URL_ to `file:///path/to/proxy.pac`, and enable _Proxy DNS when using SOCKS v5_.

To check from a shell:

```sh
curl --socks5-hostname 127.0.0.1:1080 https://ifconfig.me/ip
```

## Updating

When HSLU drops support for the installed client version, download the new `.deb` and run `./hslu-vpn build` again.
