# RemoteServiceDiscovery probes

Every new name is from the SDK `RemoteServiceDiscovery.tbd` export list. No public header, existing Darling header,
or merged PR gives any of these signatures, so each one is "signature: probe needed" (ABI risk until a Mac probe
confirms it).

Scope note: the guest evidence (`recheck-out/4000/missing.txt`, `xcode.log:5501`) binds 25 distinct names from
this framework, and master already defines all 25 (the log predates #4339 and #4369). None of the names below is
bound in that log, so they are tbd-only additions.

| Name | Signature provenance | ENOTSUP justification |
|---|---|---|
| `remote_device_get_type` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_get_alias` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_set_alias` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_copy_properties` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_copy_build_version` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_get_messaging_protocol_version` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_get_xpc_remote_connection_mode_flags` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_get_connectable` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_check_service` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_cancel` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_disconnect` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_copy_device_with_uuid` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_state_get_description` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_type_parse` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_device_xpc_remote_connection_tls_enabled` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_xpc_remote_connection_tls_enabled` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_should_encrypt_socket_data` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_copy_device` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_copy_property` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_get_xpc_remote_connection_version_flags` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_supports_feature` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_set_connect_timeout` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_set_keepalive` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_set_keepalive_time` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_set_keepinterval` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_service_set_keepcount` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_socket_poll_connect_sync` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_socket_create_connected_ipv6_pair` | signature: probe needed (guess: first argument (device/service) follows the existing getters in master; the rest is unverified) |  |
| `remote_control_connect_network_peer` | signature: probe needed (guess: int(void) copied from the merged #4369 loopback stubs) | ENOTSUP: Darling has no Bonjour, network-peer or loopback control service to switch |
| `remote_control_enable_network_peer` | signature: probe needed (guess: int(void) copied from the merged #4369 loopback stubs) | ENOTSUP: Darling has no Bonjour, network-peer or loopback control service to switch |
| `remote_control_disable_network_peer` | signature: probe needed (guess: int(void) copied from the merged #4369 loopback stubs) | ENOTSUP: Darling has no Bonjour, network-peer or loopback control service to switch |
| `remote_control_enable_bonjour` | signature: probe needed (guess: int(void) copied from the merged #4369 loopback stubs) | ENOTSUP: Darling has no Bonjour, network-peer or loopback control service to switch |
| `remote_control_disable_bonjour` | signature: probe needed (guess: int(void) copied from the merged #4369 loopback stubs) | ENOTSUP: Darling has no Bonjour, network-peer or loopback control service to switch |
| `remote_control_enable_bonjour_loopback` | signature: probe needed (guess: int(void) copied from the merged #4369 loopback stubs) | ENOTSUP: Darling has no Bonjour, network-peer or loopback control service to switch |
| `remote_control_reset_loopback` | signature: probe needed (guess: int(void) copied from the merged #4369 loopback stubs) | ENOTSUP: Darling has no Bonjour, network-peer or loopback control service to switch |
| `remote_control_resume_loopback` | signature: probe needed (guess: int(void) copied from the merged #4369 loopback stubs) | ENOTSUP: Darling has no Bonjour, network-peer or loopback control service to switch |
| `remote_control_suspend_loopback` | signature: probe needed (guess: int(void) copied from the merged #4369 loopback stubs) | ENOTSUP: Darling has no Bonjour, network-peer or loopback control service to switch |

Other probes: `remote_device_copy_build_version` key (`BuildVersion` assumed); `remote_service_supports_feature`
property (`Features` assumed); state and type description strings beyond connected, disconnected and the wildcard;
keepalive units.

Not implemented (no basis for behaviour): `bridge_version_*`, `local_device_*`, `remote_compute_*`,
`remote_device_{authenticate,browse_present*,copy_device_matching,copy_device_with_uuid_and_trust_level,
copy_local_services,copy_boot_session_uuid,copy_bridge_version_string,copy_xpc_remote_connection_tls_*,
get_bridge_version,get_heartbeat_stats,get_latest_connect_result,heartbeat,matches,reset,timesync,type_is_trusted}`,
`remote_service_{listen,get_version,copy_xpc_remote_connection_tls_*}`, `remote_socket_poll_connect_async`.
