// Basalt config, user service, and wrappers, opt-in via --profile ai. The
// service is not enabled at login: basalt-start runs it on demand.
{
	"templates": [
		{
			"action": "create",
			"name": "basalt_config.json",
			"source": "./src/basalt/",
			"target": "{{ .User.home }}/.config/basalt/",
			"profiles": ["ai"]
		}
	],
	"files": [
		{
			"action": "copy",
			"name": "basalt.service",
			"source": "./src/basalt/",
			"target": "{{ .User.home }}/.config/systemd/user/",
			"mode": "0644",
			"profiles": ["ai"]
		},
		{
			"action": "copy",
			"name": "basalt-serve",
			"source": "./src/basalt/",
			"target": "{{ .User.home }}/.local/bin/",
			"mode": "0755",
			"profiles": ["ai"]
		},
		{
			"action": "copy",
			"name": "basalt-start",
			"source": "./src/basalt/",
			"target": "{{ .User.home }}/.local/bin/",
			"mode": "0755",
			"profiles": ["ai"]
		},
		{
			"action": "copy",
			"name": "basalt-stop",
			"source": "./src/basalt/",
			"target": "{{ .User.home }}/.local/bin/",
			"mode": "0755",
			"profiles": ["ai"]
		},
		{
			"action": "copy",
			"name": "basalt-status",
			"source": "./src/basalt/",
			"target": "{{ .User.home }}/.local/bin/",
			"mode": "0755",
			"profiles": ["ai"]
		},
		{
			"action": "copy",
			"name": "basalt-model",
			"source": "./src/basalt/",
			"target": "{{ .User.home }}/.local/bin/",
			"mode": "0755",
			"profiles": ["ai"]
		}
	]
}
