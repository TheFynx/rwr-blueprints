{
	// com.docker.service is the service's key name. "Docker Desktop Service" is
	// only its display name, and rwr drives services through sc.exe, which takes
	// the key name: `sc query "Docker Desktop Service"` answers error 1060
	// (no such service) rather than reporting the running Docker helper.
	"services": [
		{
			"action": "start",
			"elevated": true,
			"name": "com.docker.service"
		},
		{
			"action": "enable",
			"elevated": true,
			"name": "com.docker.service"
		}
	]
}
