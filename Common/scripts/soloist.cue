// Spotify Soloist user service for TheFynx Spotify. The package installs the
// binary; this writes the user unit and enables it once a personal API key has
// been stored. Pairing stays a one-time manual Spotify Connect step.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"name": "soloist.sh",
			"source": "../../../Common/scripts"
		}
	]
}
