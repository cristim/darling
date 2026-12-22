# RemoteServiceDiscovery probes

Names below are exported from the framework's SDK stub; none has a public header. Each needs a Mac probe (call it
from a small native program) before its signature and result are treated as established.

- Every function marked `// probe: signature` in `src/RemoteServiceDiscovery.m`: argument types and return type.
- `remote_device_copy_build_version`: whether the key is `BuildVersion` (as for `remote_device_copy_os_build`).
- `remote_service_supports_feature`: the property that advertises features (`Features` is assumed).
- `remote_device_state_get_description`, `remote_device_type_parse`: strings for the states and types other than
  connected, disconnected and the wildcard.
- `remote_service_set_keepalive*`, `remote_service_set_connect_timeout`: argument units (seconds, milliseconds assumed).
- `remote_control_*_bonjour*`, `*_network_peer`, `*_loopback`: signatures and results with a local control daemon.

Not implemented (no probe-free behaviour to give them; the names are not in the 83 this change covers): `bridge_version_*`,
`local_device_*`, `remote_compute_*`, `remote_device_{authenticate,browse_present*,copy_device_matching,
copy_device_with_uuid_and_trust_level,copy_local_services,copy_boot_session_uuid,copy_bridge_version_string,
copy_xpc_remote_connection_tls_*,get_bridge_version,get_heartbeat_stats,get_latest_connect_result,heartbeat,
matches,reset,timesync,type_is_trusted}`, `remote_service_{listen,get_version,copy_xpc_remote_connection_tls_*}`,
`remote_socket_poll_connect_async`.
