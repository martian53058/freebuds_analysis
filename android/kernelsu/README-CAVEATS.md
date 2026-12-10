# Known limitations before handset acceptance

1. The AOSP descriptor is based on the public Android Head Tracker 1.0 example.
2. The HID feature-report request path is not yet implemented in this prototype;
   a host that requests feature reports may not discover it correctly.
3. The HID device's persistent unique ID is a generated virtual identity, not
   the Bluetooth identity of the paired FreeBuds. Audio-route association is
   therefore unresolved.
4. The daemon currently creates UHID before the socket and exits if /dev/uhid
   is unavailable. It is not launched automatically.
5. App-side IPC, lifecycle, explicit root authorization, calibration UI and
   end-to-end integration are still required.
6. ColorOS may disable dynamic HID sensor discovery or require OEM-specific
   SELinux policy. Do not add broad SELinux allow rules to bypass that.
7. Android requires at least 50 Hz support. Current measured source rate is
   about 29.6 Hz; no interpolation or sample duplication is used here.
