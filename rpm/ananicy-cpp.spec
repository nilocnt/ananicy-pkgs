%global debug_package %{nil}

%{!?pkg_version:%global pkg_version 1.2.50}
%{!?pkg_release:%global pkg_release 2}

Name:           ananicy-cpp
Version:        %{pkg_version}
Release:        %{pkg_release}%{?dist}
Summary:        Ananicy daemon with community-driven rules of CachyOS
License:        GPL-3.0-or-later
URL:            https://github.com/nilocnt/ananicy-pkgs
Source0:        ananicy-cpp-%{pkg_version}.tar.gz
BuildArch:      x86_64
BuildRequires:  systemd-rpm-macros
Requires:       systemd

%description
Ananicy (ANother Auto NICe daemon) is a C++ daemon that manages
processes' CPU and I/O priorities. This package includes the
community-driven set of rules for popular applications from CachyOS,
a ready-to-use systemd service, and configuration under /etc/ananicy.d/.

%prep
%setup -q

%build

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}
cp -a etc usr %{buildroot}/
rm -rf %{buildroot}/usr/share/lintian
install -d %{buildroot}%{_presetdir}
echo 'enable ananicy-cpp.service' > %{buildroot}%{_presetdir}/90-ananicy-cpp.preset

%post
%systemd_post ananicy-cpp.service
if [ -d /run/systemd/system ]; then
    systemctl start ananicy-cpp.service >/dev/null 2>&1 || :
fi

%preun
%systemd_preun ananicy-cpp.service

%postun
%systemd_postun_with_restart ananicy-cpp.service

%files
%dir /etc/ananicy.d
%config(noreplace) /etc/ananicy.d/ananicy.conf
%config(noreplace) /etc/ananicy.d/00-cgroups.cgroups
%config(noreplace) /etc/ananicy.d/00-types.types
/etc/ananicy.d/sort-games.sh
/etc/ananicy.d/00-default/
/usr/bin/ananicy-cpp
/usr/lib/systemd/system/ananicy-cpp.service
%{_presetdir}/90-ananicy-cpp.preset
/usr/share/doc/ananicy-cpp-rules/
/usr/share/doc/ananicy-debian/
/usr/share/metainfo/io.github.nilocnt.ananicy-debian.metainfo.xml

%changelog
* Sat Dec 19 2026 nilocnt <nilocnt@gmail.com> - 1.2.50-2
- Remove audio priority limits configuration that could interfere with Bluetooth audio.

* Fri Dec 11 2026 nilocnt <nilocnt@gmail.com> - 1.2.50-1
- Update the CachyOS rules to 1.1.50.
- Add Hyprland and Dux Shell rules.
- Package the daemon with systemd integration.
