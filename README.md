[Korean](README_ko.md) | [English](README.md)

# OpenKodo Usage for Noctalia

An independent Noctalia bar widget that shows OpenKodo subscription usage. The bar opens a panel with the 5-hour, 7-day and monthly usage percentages and reset times. Dates are shown in UTC; percentages are usage, not a currency balance.

## Requirements

- Noctalia with plugin API 42 or newer.
- An OpenKodo API key from the OpenKodo console.
- An unlocked Secret Service provider such as GNOME Keyring or KWallet, and `secret-tool` (libsecret); alternatively, KWallet and `kwallet-query`.

## Installation

Clone this repository and copy its files to Noctalia's local plugin directory:

```sh
mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}/noctalia/plugins/openkodo"
cp -r plugin.toml *.luau *.svg translations "${XDG_DATA_HOME:-$HOME/.local/share}/noctalia/plugins/openkodo/"
noctalia msg plugins enable kmw/openkodo
```

Run these commands from the cloned repository. In Noctalia's settings, add `kmw/openkodo:bar` to a bar. Click the bar widget to open its panel. In the bar widget settings, enable **Show 7-day usage in bar** and/or **Show monthly usage in bar** to display those percentages alongside the 5-hour usage. Both options are off by default. The plugin follows Noctalia's Korean or English language setting.

## API key

The plugin stores no key in its settings or files. Pick one of these backends and unlock its keyring when prompted. The command-line tools must be available to the Noctalia process; if necessary, set their full paths in the plugin settings.

### Secret Service: GNOME Keyring or KWallet

This is the default backend. On KDE, enable **Use KWallet for the Secret Service interface** in KDE Wallet settings. Start and unlock the selected Secret Service provider; only one provider can own the Secret Service bus name at a time. Then run:

```sh
secret-tool store --label='OpenKodo API key' service noctalia-openkodo account api-key
```

At the terminal's `Password:` prompt, paste your **full OpenKodo API key**. The input is hidden. If a keyring creation or unlock dialog appears, enter the **keyring password** there. These are different credentials. The same command replaces the stored key.

### Native KWallet

If you do not use KWallet's Secret Service interface, choose **KWallet (native)** under the plugin's **Credential backend** setting. The default wallet name is `kdewallet`; set **KWallet name** if yours differs. Store the key as a password in folder `Passwords`, entry `noctalia-openkodo-api-key`, for example using KWalletManager, or run this in bash or zsh:

```sh
read -rs OPENKODO_KEY
printf '%s' "$OPENKODO_KEY" | kwallet-query -f Passwords -w noctalia-openkodo-api-key kdewallet
unset OPENKODO_KEY
```

Paste the complete API key after running `read` and press Enter; no prompt or characters are shown. Replace `kdewallet` with your wallet name. Unlock the wallet if requested. The command overwrites that entry. Do not put the key directly into a shell command or shell history.

The plugin polls every 60 seconds by default (minimum 30 seconds). After changing a key, wait for the next refresh or run:

```sh
noctalia msg plugin kmw/openkodo:usage all refresh
```

The key is retrieved from the selected keyring and used in a native HTTPS request; it is not included in process arguments, plugin settings or shared state. A locked or unavailable keyring, a missing key, authentication failures and network errors are shown in the widget.

<sub>The supplied mark and official outlined wordmarks are OpenKodo assets. OpenKodo and its marks are trademarks of OpenKodo. This project is independent and does not imply endorsement. See the [OpenKodo brand guidelines](https://openkodo.ai/brand) and [API reference](https://openkodo.ai/docs/api). Plugin code is MIT licensed; the brand assets are subject to OpenKodo's own terms.</sub>
