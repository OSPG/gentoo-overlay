# Copyright 2023 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# This ebuild depens on the next overlays:
# 	- guru 
# 	- nix-guix

EAPI=8

DESCRIPTION="My configuration"

SLOT="0"
KEYWORDS="~amd64"

IUSE="+stkw0-desktop stkw0-work"
RESTRICT="test"

DEPEND="
	app-admin/eclean-kernel
	app-admin/needrestart
	app-editors/vim
	app-misc/godedupe
	app-misc/zclock
	app-portage/eix
	app-portage/pfl
	app-portage/genlop
	app-portage/gentoolkit
	app-shells/atuin
	app-shells/gentoo-zsh-completions
	app-shells/extra-portage-conf
	app-shells/zsh
	app-shells/zsh-completions
	dev-build/steve
	dev-debug/strace
	media-fonts/kochi-substitute
	media-fonts/ja-ipafonts
	net-analyzer/netcat
	net-misc/chrony
	net-misc/keychain
	net-vpn/tailscale
	sec-policy/apparmor-profiles
	sec-policy/apparmor-community
	sys-apps/apparmor
	sys-apps/apparmor-utils
	sys-apps/bat
	sys-apps/eza
	sys-apps/lm-sensors
	sys-apps/ripgrep
	sys-apps/zmem
	sys-fs/btrfs-progs
	sys-kernel/installkernel[grub]
	sys-process/htop

	stkw0-desktop? (
		app-admin/qtpass
		app-admin/sudo
		app-arch/unrar
		app-backup/restic
		app-benchmarks/hyperfine
		app-doc/stdman
		app-misc/diff-so-fancy
		app-misc/wayland-utils
		app-i18n/translate-shell
		app-office/libreoffice
		app-text/aha
		dev-util/vulkan-tools
		gui-apps/deskflow
		gui-terms/alacritty
		kde-apps/ark
		kde-apps/dolphin
		kde-apps/kompare
		kde-apps/ffmpegthumbs
		kde-apps/filelight
		kde-apps/kdepim-addons
		kde-misc/kdeconnect
		kde-misc/plasma-pass
		kde-plasma/plasma-meta
		mail-client/thunderbird
		media-fonts/twemoji
		media-gfx/feh
		media-video/mpv
		media-sound/yamp2
		net-dns/avahi
		net-dns/bind
		net-dns/dnscrypt-proxy
		net-news/rssguard
		net-irc/quassel[-server]
		sci-ml/ollama
		www-client/firefox
		x11-apps/xdpyinfo

		!stkw0-work? (
			app-misc/birthday
			app-misc/catt
			app-text/pdf2djvu
			media-gfx/darktable
			media-gfx/digikam
			media-video/jellyfin-desktop
			mpv-plugin/mpv-autosub
			net-im/discord
			net-im/nheko
			net-im/telegram-desktop
			net-misc/yt-dlp
			net-p2p/qbittorrent
			net-p2p/syncthing
		)

		stkw0-work? (
			app-benchmarks/hyperfine
			app-text/doxygen
			app-containers/docker
			app-containers/docker-buildx
			app-containers/docker-cli
			dev-util/ccache
			dev-util/codex
			dev-util/cppcheck
			dev-util/kdevelop
			dev-util/meld
			dev-util/pycharm-professional
			media-sound/supersonic
			net-analyzer/wireshark
			net-im/slack
			net-misc/remmina[vnc]
			sci-electronics/logic-bin
			sys-apps/nix
			sys-auth/nss-mdns
		)
	)
"
RDEPEND="${DEPEND}"

S="${FILESDIR}"

src_install() {
	insinto /etc/zsh
	doins "${FILESDIR}/zsh/"*

	for i in /home/*; do
		insinto "$i/.config/alacritty"
		doins "${FILESDIR}/alacritty.toml"

		insinto "$i/.gnupg"
		doins "${FILESDIR}/gpg-agent.conf"

		insinto "$i/.config/git"
		doins "${FILESDIR}/ignore"
	done

	insinto /etc/portage/sets
	for i in ${FILESDIR}/sets/*; do
		doins "${i}"
	done
}

pkg_config() {
	rc-update add dnscrypt-proxy default
	rc-service dnscrypt-proxy start

	rc-update add chronyd default
	rc-service chronyd start

	rc-update add tailscale default
	rc-service tailscale start

	rc-update add steve default
	rc-service steve start

	if use stkw0-work; then
		rc-update add docker default
		rc-service docker start

		rc-update add avahi-daemon default
		rc-service avahi-daemon start
		# For the client-side eddit /etc/nsswitch.conf 
		
		rc-update add nix-daemon default
		rc-service nix-daemon start
	fi

	if use stkw0-desktop; then
		# Ensure same basic plasma settings
		cd /home
		elog "Updating kwinrc"
		for i in *; do
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Rows "3"' $i || die
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Number "9"' $i || die
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Name_1 "💻1"' $i || die
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Name_2 "💻2"' $i || die
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Name_3 "💻3"' $i || die
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Name_4 "✒"' $i || die
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Name_5 "⚒"' $i || die
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Name_6 "🩺"' $i || die
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Name_7 "🕯"' $i || die
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Name_8 "🌏"' $i || die
			su -c 'kwriteconfig6 --file kwinrc --group "Desktops" --key Name_9 "🗨"' $i || die
			su -c 'kwriteconfig6 --file kglobalshortcutsrc --group services --group Alacritty.desktop --key New "Meta+Shift+Return"' $i || die
			su -c 'kwriteconfig6 --file kcminputrc --group ButtonRebinds --group Mouse --key ExtraButton3 "Key,Ctrl+Alt+A"' $i || die
		done
		elog "Updating git"
		for i in *; do
			su -c 'git config --global branch.sort -committerdate' $i || die
			su -c 'git config --global tag.sort version:refname' $i || die
			su -c 'git config --global init.defaultBranch main' $i || die
			su -c 'git config --global diff.algorithm histogram' $i || die
			su -c 'git config --global diff.colorMoved plain' $i || die
			su -c 'git config --global diff.renames true' $i || die
			su -c 'git config --global diff.mnemonicPrefix true' $i || die
			su -c 'git config --global merge.conflictstyle zdiff3' $i || die
			su -c 'git config --global pull.rebase merges' $i || die
			su -c 'git config --global core.pager "diff-so-fancy | less --tabs=4 -RF"' $i || die
			su -c 'git config --global interactive.diffFilter "diff-so-fancy --patch"' $i || die
		done
	fi
}
