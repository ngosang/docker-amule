# Changelog

## 3.3.0-1 (unreleased)

* **Breaking changes**, read "Upgrading to 3.3.0" in the README before upgrading:
  * amulegui and amulecmd have to be updated too, older versions can't connect
  * The legacy Web UI (amuleweb) and the `LEGACY_AMULEWEB_ENABLED` variable are removed
  * Going back to the previous image needs a manual step
* Update aMule to 3.3.0 stable release
* Build aMule with uTP, QUIC and NAT traversal, on by default since aMule 3.3.0. NAT traversal lets two Low ID clients connect to each other
* The length, bitrate and codec of shared files are now read by a helper included in aMule, instead of the bundled `ffprobe`
* `GUI_PWD` and the Web UI keep working with the new way aMule stores the External Connections password
* `remote.conf` keeps the External Connections password digest in `[EC] PasswordMD5`, updated on every start and readable only by its owner
* Passwords are only printed in the logs when they are generated randomly, not when you set them
* The auto restart mod now shows "Restarting aMule..." in the container logs
* Remove unused settings from the default configuration files. Only affects new configurations

## 3.2.0-1 (2026/10/28)

* **Security release:** aMule 3.2.0 fixes 15 vulnerabilities, all of them present in 3.1.0. Some upstream defaults changed for safety, read the "Upgrading to 3.2.0" section of the README and the upstream [release notes](https://amule-org.github.io/changelog/3.2.0)
* Update aMule to 3.2.0 stable release
* Create `allowed-remote-dirs.dat` in the configuration volume with `/downloads` and the incoming and temp directories of `amule.conf`. aMule 3.2.0 refuses download and shared folders set from the Web UI, amulegui or the API outside the roots listed there, and leaves it empty by default. Add your other mounted folders to that file to manage them from the Web UI. An existing file is not changed
* amuleapi now logs in to aMule with the External Connections password digest from `amule.conf` (`PasswordMD5` in `amuleapi.conf`), kept in sync on every start. The plain text password is removed from `amuleapi.conf`, and `GUI_PWD` is no longer required to upgrade a configuration created by an older image
* Set the Web UI passwords through stdin, so they don't show up in the process list
* Stop sharing Office documents on configurations that kept the 3.1.0 default `ExcludeSharePatterns`, as aMule 3.2.0 does on new ones. A custom list is not changed
* Add `WEBUI_BASE_PATH` environment variable to serve the Web UI and REST API under a sub-path behind a reverse proxy. Not set by default
* Remove the `Ed2kServersUrl`, `DateTimeFormat`, `ShowAllNotCats` and `SplitterbarPosition` keys from the default `amule.conf` template. aMule 3.2.0 removes them and moves the server list address to `addresses.dat`. Only affects new configurations
* Migrate the old default nickname `http://www.aMule.org` to the current aMule default `https://amule-org.github.io` on existing configurations. Custom nicknames are not changed

## 3.1.0-1 (2026/09/21)

* **Breaking change:** the aMule Web UI (amuleweb) is replaced by amuleapi and its new Web UI, on the same port 4711. There are now two separate passwords: `GUI_PWD` is the External Connections password (used by amulegui/amulecmd and internally by amuleapi, it does **not** log you into the web page) and is required on existing configurations, so the container stops with an explanatory error if it is missing; `WEBUI_PWD` is the one you actually log in to the Web UI with, and if you don't set it a random admin password is generated and only printed to the container logs (`docker logs amule`). The old Web UI password is not migrated, and your amulegui/amulecmd clients have to be updated with the new `GUI_PWD`. Back up your configuration volume and read the "Upgrading to 3.1.0" section of the README before upgrading
* Update aMule to 3.1.0 stable release
* Add `LEGACY_AMULEWEB_ENABLED` environment variable to keep the deprecated legacy Web UI (amuleweb) instead of amuleapi. Disabled by default
* amuleapi also serves the aMule REST API under `/api/v1/`, on the same port and with the same credentials as the Web UI.
* Add `WEBUI_GUEST_PWD` environment variable to enable the new read-only guest account of the Web UI. Disabled by default
* Add `WEBUI_ENABLED` environment variable to disable the Web UI and REST API service, running only the amuled daemon (headless, reachable through External Connections). Enabled by default
* The Web UI settings now live in the new `amuleapi.conf` file of the configuration volume (bind address, port, CORS and static files). The `[WebServer]` section of `amule.conf` is only used in legacy mode
* UPnP does not forward the Web UI port anymore, amuleapi has no UPnP support. Only relevant with network_mode: host and `UPnPWebServerEnabled=1`
* Update the default `amule.conf` template to match aMule 3.1.0 defaults (removed keys, updated values and new sections). Only affects new configurations
* Build with IP2Country support to show country flags in the Web UI and amulegui, and country codes in amulecmd. Enabled by default with the DB-IP database, downloaded to `geoip.mmdb` in the configuration volume. It can be disabled in Preferences -> IP2Country
* Include a minimal `ffprobe` from FFmpeg 9.0.1 (~3 MB) in the Docker image and enable media metadata extraction by default, so the length, bitrate and codec of your shared files are advertised in other clients' search results. It can be disabled in Preferences -> Files -> Media metadata extraction
* Build wxWidgets from source instead of installing the Debian wxGTK packages. A wx bug crashes amuled during the startup downloads.
* Fix 'Permission denied' error (error 13) on `shareddir-recursive.dat` left read-only by old image versions. The auto share mod used to lock the file with `chmod 444` and the ownership fix never restored the mode
* Files created before the supervisor starts now honour the `UMASK` environment variable, like the ones created by aMule itself
* Give each s6 service its own logger so their output no longer interleaves mid-line in the Docker log

## 3.0.1-2 (2026/08/21)

* Fix directories chown error on network mounts (NFS, CIFS/SMB). Now a warning is shown at startup instead of an error. Check the `FIX_PERMISSIONS` environment variable
* Rebuild with latest base Docker image

## 3.0.1-1 (2026/06/25)

* Note: This version contains many fixes in the aMule WebUI. Fixed upstream
* Update aMule to 3.0.1 stable release
* Re-enable UPnP support. Requires network_mode: host
* Fix shared directories permission error. Fixed upstream
* Fix corrupted log output for non-ASCII paths. Fixed upstream
* Rebuild with latest base Docker image

## 3.0.0-2 (2026/06/20)

* Configure the C.UTF-8 locale to handle non-ASCII paths correctly
* Rebuild with latest base Docker image

## 3.0.0-1 (2026/06/09)

* **Major release:** Please read this changelog carefully before upgrading. It is strongly recommended to back up your aMule config folder and to create new `amule.conf` and `remote.conf` files with default values.
* Update aMule to 3.0.0 stable release
* Replace Alpine Linux base Docker image with Debian trixie-slim (required for debug and backtraces)
* Update supported architectures: add linux/386 and linux/arm/v5, drop linux/arm/v6
* Enable symbolized crash backtraces. When aMule crashes you will see function names in the log traces
* Update default amule.conf and remote.conf templates to match aMule 3.0.0 defaults (new keys, updated values and HTTPS URLs)
* Fix corrupted log output for shared files and directories with non-ASCII names
* Install ca-certificates for HTTPS downloads (nodes.dat, server.met, ipfilter.zip)
* Remove UPnP support. It only works with Docker host networking (network_mode: host)
* Remove GeoIP/IP2Country support. The remote GUI (amulegui) keeps working (resolves country flags client-side)
* Remove AmuleWebUI-Reloaded theme (not compatible with aMule 3.0.0). Existing configs are migrated to the default theme
* Remove man pages from the Docker image. You can use 'command --help' to get similar information
* Remove fix Kad graph mod (MOD_FIX_KAD_GRAPH). Bug fixed upstream in aMule 3.0.0
* Remove fix Kad bootstrap mod (MOD_FIX_KAD_BOOTSTRAP). Bug fixed upstream in aMule 3.0.0
* Simplify auto share mod (MOD_AUTO_SHARE) to use aMule 3.0.0 native recursive shares (shareddir-recursive.dat)
* Update aMule repository URL to https://github.com/amule-org/amule
* Build aMule from source using CMake (new upstream build system)
* Unify Dockerfile and Dockerfile.develop parameterized by the AMULE_REF build argument (accepts a tag, branch or commit)
* New Dockerfile.debug (debug tag) built in Debug mode with debugging tools (gdb, strace, lsof, heaptrack) to diagnose crashes
* Optimize build time by performing shallow git clones
* Update README.md and docker-compose.yml

## 2.3.3-22 (2026/05/15)

* New Docker image for aMule development version. Check available Docker tags in the README
* Update default paths: INCOMING_DIR=/downloads/incoming, TEMP_DIR=/downloads/temp. Please read the README and update your paths accordingly
* Fix exit code handling when the Docker container stops: SIGINT/SIGTERM signals are now properly captured
* Replace entrypoint with s6-overlay supervisor for improved process management and reliability
* Run amuleweb as a supervised process to enable automatic restart on failure
* Add FIX_PERMISSIONS environment variable to automatically set ownership of incoming and temp directories
* Add UMASK environment variable (default: 0002, resulting in 664/775 permissions)
* Document INCOMING_DIR, TEMP_DIR, UMASK and FIX_PERMISSIONS environment variables in README
* Refactor entrypoint scripts
* Clean up architecture-specific Docker tags in CI pipeline
* Update GitHub Actions runners to Node.js 24

## 2.3.3-21 (2026/05/12)

* Build aMule from source code
* Update AmuleWebUI-Reloaded theme
* Update GitHub actions
* Remove package.json file and use VERSION file instead
* Update base Docker image to Alpine Linux 3.23

## 2.3.3-20 (2025/10/29)

* Update AmuleWebUI-Reloaded theme (fixes udp_port and reconn_en options)
* Fix file ownership for nodes.dat and shareddir.dat
* Fix duplicate paths in MOD_AUTO_SHARE_DIRECTORIES env var
* Make /incoming and /temp paths customizable with INCOMING_DIR and TEMP_DIR env vars
* Replace base Docker image with Alpine Linux 3.22

## 2.3.3-19 (2025/02/05)

* Update AmuleWebUI-Reloaded theme
* Update docker-compose to the latest specification
* Rebuild with latest base Docker image

## 2.3.3-18 (2024/05/31)

* Rebuild with latest base Docker image

## 2.3.3-17 (2024/01/20)

* Fix MOD_AUTO_SHARE to re-scan directories after aMule restart
* Rebuild with latest base Docker image

## 2.3.3-16 (2023/10/21)

* Improve download cache/speed. FileBufferSizePref=1400
* Include useful information in the readme
* Rebuild with latest base Docker image

## 2.3.3-15 (2023/10/03)

* Add fix Kad bootstrap mod. MOD_FIX_KAD_BOOTSTRAP
* Rebuild with latest base Docker image

## 2.3.3-14 (2023/01/15)

* Add cURL package
* Rebuild with latest base Docker image
* CI/CD: Update GitHub Actions

## 2.3.3-13 (2022/11/29)

* Add linux/riscv64 architecture
* Rebuild with latest base Docker image

## 2.3.3-12 (2022/11/06)

* Execute mod auto_share after mod auto_restart
* Improve traces for mod auto_restart
* Exit on error in the entrypoint

## 2.3.3-11 (2022/09/23)

* Fix Dockerfile with new Alpine Edge packages
* Remove riscv64 architecture
* Update AmuleWebUI-Reloaded theme
* Commit Changelog.md

## 2.3.3-10 (2022/08/29)

* Overwrite the passwords if environment variables are set
* Remove linux/386 architecture
* Add linux/riscv64 architecture

## 2.3.3-9 (2022/07/28)

* Rebuild with latest base Docker Image

## 2.3.3-8 (2022/06/03)

* Update GeoLiteCountryUpdateUrl and StatsServerURL URLs
* Rebuild with latest base Docker Image

## 2.3.3-7 (2022/02/19)

* Fix MOD_AUTO_RESTART starting multiple cron tasks
* Use su command instead of sudo to run aMule
* Require obfuscation by default (IsClientCryptLayerRequired=1)
* Increase slot upload speed to 50 KB/s = 400Kb/s by default (SlotAllocation=50)

## 2.3.3-6 (2022/02/13)

* Use pre-compiled packages to improve Docker build time
* Include man documentation

## 2.3.3-5 (2022/02/13)

* Replace Docker base image with Alpine 3.15
* Remove support for mips64le arch, include arm/v6 arch
* Add auto restart mod. MOD_AUTO_RESTART
* Add auto share mod. MOD_AUTO_SHARE
* Add fix Kad graph mod. MOD_FIX_KAD_GRAPH

## 2.3.3-4 (2022/01/15)

* Update base Docker image
* Do not remove dead ED2K servers (RemoveDeadServer=0)

## 2.3.3-3 (2022/01/09)

* Install locales and set en_US.UTF-8 Resolves #4
* Change default Ed2kServersUrl to emule-security.org

## 2.3.3-2 (2021/07/04)

* Docker image size is halved
* Update base Docker image

## 2.3.3-1 (2021/06/06)

* First release
* aMule 2.3.3 from Debian Bullseye
* Add AmuleWebUI-Reloaded theme
* Fix issue amule-project/amule#265
