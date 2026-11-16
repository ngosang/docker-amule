#!/usr/bin/env sh

AMULE_UID=${PUID:-1000}
AMULE_GID=${PGID:-1000}

# /incoming and /temp: volumes of image versions before 2.3.3-22
if [ -n "${INCOMING_DIR}" ]; then
    AMULE_INCOMING="${INCOMING_DIR}"
elif [ -d "/incoming" ]; then
    printf "[INIT] Legacy directory /incoming detected. Using it for backward compatibility.\n"
    AMULE_INCOMING="/incoming"
else
    AMULE_INCOMING="/downloads/incoming"
fi

if [ -n "${TEMP_DIR}" ]; then
    AMULE_TEMP="${TEMP_DIR}"
elif [ -d "/temp" ]; then
    printf "[INIT] Legacy directory /temp detected. Using it for backward compatibility.\n"
    AMULE_TEMP="/temp"
else
    AMULE_TEMP="/downloads/temp"
fi
AMULE_HOME=/home/amule/.aMule
AMULE_CONF=${AMULE_HOME}/amule.conf
REMOTE_CONF=${AMULE_HOME}/remote.conf
AMULEAPI_CONF=${AMULE_HOME}/amuleapi.conf
AMULEAPI_PASSWORDS=${AMULE_HOME}/amuleapi-passwords

printf "[INIT] Starting aMule configuration ...\n"

AMULE_GROUP="amule"
if grep -q ":${AMULE_GID}:" /etc/group; then
    printf "[INIT] Group %s already exists. Won't be created.\n" "${AMULE_GID}"
    AMULE_GROUP=$(getent group "${AMULE_GID}" | cut -d: -f1)
    printf "[INIT] Group %s with GID %s will be used as amule group.\n" "${AMULE_GROUP}" "${AMULE_GID}"
else
    printf "[INIT] Creating group %s with GID %s ...\n" "${AMULE_GROUP}" "${AMULE_GID}"
    groupadd -g "${AMULE_GID}" "${AMULE_GROUP}"
fi

AMULE_USER="amule"
if grep -q ":${AMULE_UID}:" /etc/passwd; then
    printf "[INIT] User %s already exists. Won't be added.\n" "${AMULE_UID}"
    AMULE_USER=$(getent passwd "${AMULE_UID}" | cut -d: -f1)
    printf "[INIT] User %s with UID %s will be used as amule user.\n" "${AMULE_USER}" "${AMULE_UID}"
else
    printf "[INIT] Creating user %s with UID %s ...\n" "${AMULE_USER}" "${AMULE_UID}"
    useradd -u "${AMULE_UID}" -g "${AMULE_GROUP}" -s "/usr/sbin/nologin" -d "/home/amule" -M -N "${AMULE_USER}"
fi

mkdir -p "${AMULE_INCOMING}" "${AMULE_TEMP}" "${AMULE_HOME}"

AMULE_GUI_PWD="${GUI_PWD}"

if [ ! -f ${AMULE_CONF} ]; then
    if [ -z "${AMULE_GUI_PWD}" ]; then
        AMULE_GUI_PWD=$(pwgen -s 14)
        printf "[INIT] Remote GUI password: %s\n" "${AMULE_GUI_PWD}"
    fi
    printf "[INIT] Generating default %s ...\n" "${AMULE_CONF}"
    cat > ${AMULE_CONF} <<- EOM
[eMule]
Nick=https://amule-org.github.io
QueueSizePref=50
MaxUpload=0
MaxDownload=0
SlotAllocation=20
Port=4662
UDPPort=4672
UDPEnable=1
Address=
Autoconnect=1
MaxSourcesPerFile=300
MaxConnections=500
MaxConnectionsPerFiveSeconds=50
RemoveDeadServer=1
DeadServerRetry=3
ServerKeepAliveTimeout=0
Reconnect=1
Scoresystem=1
Serverlist=0
AddServerListFromServer=0
AddServerListFromClient=0
SafeServerConnect=0
AutoConnectStaticOnly=0
UPnPEnabled=0
UPnPTCPPort=50000
SmartIdCheck=1
ConnectToKad=1
ConnectToED2K=1
TempDir=${AMULE_TEMP}
IncomingDir=${AMULE_INCOMING}
ICH=1
AICHTrust=0
CheckDiskspace=1
MinFreeDiskSpace=500
AddNewFilesPaused=0
PreviewPrio=0
ManualHighPrio=0
StartNextFile=0
StartNextFileSameCat=0
StartNextFileAlpha=0
FileBufferSizePref=1000
DAPPref=1
UAPPref=1
AllocateFullFile=0
OSDirectory=${AMULE_HOME}
OnlineSignature=0
OnlineSignatureUpdate=5
EnableTrayIcon=0
MinToTray=0
Notifications=0
ConfirmExit=1
StartupMinimized=0
3DDepth=10
ToolTipDelay=1
ShowOverhead=0
ShowInfoOnCatTabs=1
VerticalToolbar=0
GeoIPEnabled=1
VideoPlayer=
StatGraphsInterval=3
statsInterval=30
DownloadCapacity=12500
UploadCapacity=2500
StatsAverageMinutes=5
VariousStatisticsMaxValue=100
SeeShare=2
FilterLanIPs=1
ParanoidFiltering=1
IPFilterAutoLoad=1
IPFilterURL=https://upd.emule-security.org/ipfilter.zip
FilterLevel=127
IPFilterSystem=0
FilterMessages=1
FilterAllMessages=0
MessagesFromFriendsOnly=0
MessageFromValidSourcesOnly=1
FilterWordMessages=0
MessageFilter=
ShowMessagesInLog=1
FilterComments=0
CommentFilter=
ShareHiddenFiles=0
AutoRescanSharedDirs=1
FollowSymlinksInShares=1
NewVersionCheck=0
AdvancedSpamFilter=1
MessageUseCaptchas=1
Language=
YourHostname=
AllcatType=0
SmartIdState=0
DropSlowSources=0
KadNodesUrl=https://upd.emule-security.org/nodes.dat
ShowRatesOnTitle=0
GeoLiteCountryUpdateUrl=
StatsServerName=Shorty's ED2K stats
StatsServerURL=https://ed2k.shortypower.org/?hash=
CreateSparseFiles=1
[Browser]
OpenPageInTab=1
CustomBrowserString=
[Proxy]
ProxyEnableProxy=0
ProxyType=0
ProxyName=
ProxyPort=1080
ProxyEnablePassword=0
ProxyUser=
ProxyPassword=
[ExternalConnect]
UseSrcSeeds=0
AcceptExternalConnections=1
ECAddress=
ECPort=4712
UPnPECEnabled=0
ShowProgressBar=1
ShowPercent=1
UseSecIdent=1
IpFilterClients=1
IpFilterServers=1
TransmitOnlyUploadingClients=0
AuthFailureThreshold=10
AuthFailureWindowSeconds=60
AuthLockoutSeconds=300
[AmuleApi]
Enabled=0
BindAddress=127.0.0.1
HttpPort=4713
[MediaMetadata]
Enabled=1
[GUI]
HideOnClose=0
AppImageIntegrationDeclined=0
[Razor_Preferences]
FastED2KLinksHandler=1
[SkinGUIOptions]
Skin=
[Statistics]
MaxClientVersions=0
[Obfuscation]
IsClientCryptLayerSupported=1
IsCryptLayerRequested=1
IsClientCryptLayerRequired=1
CryptoPaddingLenght=254
CryptoKadUDPKey=138123518
[PowerManagement]
PreventSleepWhileDownloading=0
[UserEvents]
[UserEvents/DownloadCompleted]
CoreEnabled=0
CoreCommand=
GUIEnabled=0
GUICommand=
[UserEvents/NewChatSession]
CoreEnabled=0
CoreCommand=
GUIEnabled=0
GUICommand=
[UserEvents/OutOfDiskSpace]
CoreEnabled=0
CoreCommand=
GUIEnabled=0
GUICommand=
[UserEvents/ErrorOnCompletion]
CoreEnabled=0
CoreCommand=
GUIEnabled=0
GUICommand=
EOM
fi

# Migrations of configurations created by older image versions. They run before
# amuled --set-ec-pass-stdin below, which rewrites amule.conf
# Before 3.0.0-1: the old default nickname. A custom one is kept
sed -i 's|^Nick=http://www.aMule.org$|Nick=https://amule-org.github.io|' "${AMULE_CONF}"
# Before 3.1.0-1: IP2Country was off. amuled saves GeoIPSource, so a later opt-out is kept
if ! grep -q '^GeoIPSource=' "${AMULE_CONF}"; then
    sed -i 's/^GeoIPEnabled=.*/GeoIPEnabled=1/' "${AMULE_CONF}"
fi
# Saved by 3.1.0-1: its default ExcludeSharePatterns shares Office documents. Removing it
# applies the current default. A custom list is kept
if grep -qxF 'ExcludeSharePatterns=.DS_Store|._*|.Spotlight-V100|.Trashes|.fseventsd|.DocumentRevisions-V100|.TemporaryItems|.apdisk|Thumbs.db|ehthumbs.db|desktop.ini|.directory' "${AMULE_CONF}"; then
    sed -i '/^ExcludeSharePatterns=/d' "${AMULE_CONF}"
fi
# Before 3.0.1-1: the auto share mod left shareddir-recursive.dat read-only, and aMule rewrites it
chmod u+rw "${AMULE_HOME}"/shareddir*.dat 2>/dev/null || true
# Before 3.3.0-1: the legacy Web UI
if [ "${LEGACY_AMULEWEB_ENABLED}" = "true" ]; then
    printf "[INIT] WARNING: LEGACY_AMULEWEB_ENABLED is ignored, amuleweb was removed in aMule 3.3.0.\n"
fi

# amuleapi runs as its own service, so amuled must not start it
sed -i '/^\[AmuleApi\]/,/^\[/{s/^Enabled=.*/Enabled=0/}' "${AMULE_CONF}"

# amuled keeps only a verifier of the EC password; its clients need the MD5 digest
if [ -n "${AMULE_GUI_PWD}" ]; then
    # A muleLock left by an unclean stop is owned by PUID and makes this root run fail
    rm -f "${AMULE_HOME}/muleLock"
    if ! EC_PASS_LOG=$(printf '%s\n' "${AMULE_GUI_PWD}" | amuled --config-dir="${AMULE_HOME}" --set-ec-pass-stdin 2>&1); then
        printf "%s\n[INIT] ERROR: could not save the External Connections password.\n" "${EC_PASS_LOG}"
        exit 1
    fi
    printf '%s\n' "${EC_PASS_LOG}"
    # The digest comes from amuleapi, since aMule's MD5 differs from md5sum for non-ASCII passwords
    EC_TMP=$(mktemp -d)
    printf '%s\n' "${AMULE_GUI_PWD}" | amuleapi --config-dir="${EC_TMP}" --no-log-file --set-ec-pass-stdin >/dev/null
    AMULE_EC_HASH=$(sed -n 's/^PasswordMD5=//p' "${EC_TMP}/amuleapi.conf")
    rm -r "${EC_TMP}"
else
    # PasswordMD5, or ECPassword and [EC] Password from configs before 3.3.0-1
    AMULE_EC_HASH=$(sed -sn -e 's/^ECPassword=//p' -e 's/^PasswordMD5=//p' -e '/^\[EC\]/,/^\[/s/^Password=//p' \
        "${AMULE_CONF}" "${REMOTE_CONF}" "${AMULEAPI_CONF}" 2>/dev/null | grep -x '[0-9a-fA-F]\{32\}' | head -n 1)
    [ -n "${AMULE_EC_HASH}" ] || printf "[INIT] WARNING: External Connections password not found. Set GUI_PWD to fix it.\n"
fi

# Clients refuse a file with both [EC] Password (old key) and PasswordMD5
sync_ec_digest() {
    [ -n "${AMULE_EC_HASH}" ] || return 0
    [ -f "$1" ] || printf "[INIT] Generating default %s ...\n" "$1"
    grep -q '^\[EC\]' "$1" 2>/dev/null || printf '[EC]\n' >> "$1"
    sed -i -e '/^\[EC\]/,/^\[/{/^Password=/d;/^PasswordMD5=/d}' \
        -e "/^\[EC\]/a PasswordMD5=${AMULE_EC_HASH}" "$1"
    chmod 600 "$1"
}
sync_ec_digest "${REMOTE_CONF}"
[ ! -f "${AMULEAPI_CONF}" ] || sync_ec_digest "${AMULEAPI_CONF}"

if [ "${WEBUI_ENABLED:-true}" = "true" ]; then
    if [ ! -f "${AMULEAPI_CONF}" ]; then
        printf "[INIT] Generating default %s ...\n" "${AMULEAPI_CONF}"
        cat > ${AMULEAPI_CONF} <<- EOM
[Server]
BindAddress=0.0.0.0
Port=4711
AllowCORS=0
StaticRoot=
[Auth]
LoginFailureWindowSeconds=60
LoginFailureThreshold=5
LoginLockoutSeconds=300
[Streaming]
EventBusRingCapacity=16384
EOM
        sync_ec_digest "${AMULEAPI_CONF}"
    fi

    # Sub-path for a reverse proxy, such as /amule
    sed -i '/^\[Server\]/,/^\[/{/^BasePath=/d}' "${AMULEAPI_CONF}"
    if [ -n "${WEBUI_BASE_PATH}" ]; then
        sed -i "/^\[Server\]/a BasePath=${WEBUI_BASE_PATH}" "${AMULEAPI_CONF}"
    fi

    # amuleapi refuses to start, or to set passwords, if its files are accessible by group or others
    chmod 600 "${AMULE_HOME}"/amuleapi* 2>/dev/null || true

    # Web UI passwords. Stored salted and stretched, so they can only be replaced
    if [ -n "${WEBUI_PWD}" ] || [ ! -f "${AMULEAPI_PASSWORDS}" ]; then
        AMULE_WEBUI_PWD="${WEBUI_PWD:-$(pwgen -s 14)}"
        [ -n "${WEBUI_PWD}" ] || printf "[INIT] Web UI password: %s\n" "${AMULE_WEBUI_PWD}"
        printf '%s\n' "${AMULE_WEBUI_PWD}" | amuleapi --config-dir="${AMULE_HOME}" --no-log-file --set-admin-pass-stdin
    fi
    # Defined but empty disables the read-only guest account, the amuleapi default
    if [ -n "${WEBUI_GUEST_PWD+x}" ]; then
        printf '%s\n' "${WEBUI_GUEST_PWD}" | amuleapi --config-dir="${AMULE_HOME}" --no-log-file --set-guest-pass-stdin
    fi
fi

# Remote clients can only set folders under the roots in this file, empty by default. Seeded
# once, later edits are kept
ALLOWED_REMOTE_DIRS=${AMULE_HOME}/allowed-remote-dirs.dat
if [ ! -f "${ALLOWED_REMOTE_DIRS}" ]; then
    printf "[INIT] Generating default %s ...\n" "${ALLOWED_REMOTE_DIRS}"
    { printf '/downloads\n'; sed -n 's/^IncomingDir=//p;s/^TempDir=//p' "${AMULE_CONF}"; } | tr -d '\r' | sort -u > "${ALLOWED_REMOTE_DIRS}"
fi

# Never fails, since the entrypoint runs with set -e and chown is rejected on NFS or CIFS/SMB
fix_permissions() {
    chown -R "${AMULE_UID}:${AMULE_GID}" "$1" 2>/dev/null && return 0
    printf "[INIT] WARNING: could not change the ownership of %s. This is expected on NFS or CIFS/SMB mounts: set PUID/PGID to match the share, or set FIX_PERMISSIONS=false to skip this step for the download directories.\n" "$1"
}
# amuled runs as PUID/PGID. FIX_PERMISSIONS only gates the download directories
fix_permissions "${AMULE_HOME}"
if [ "${FIX_PERMISSIONS:-true}" = "true" ]; then
    fix_permissions "${AMULE_INCOMING}"
    fix_permissions "${AMULE_TEMP}"
fi
