// Work SSH key. no_passphrase is deliberately ABSENT: ssh-keygen then
// prompts for a passphrase (interactive is the default, and the entry pins it
// so a non-interactive run cannot mint an unencrypted key). Enrollment to the
// work GitHub is manual; no personal-GitHub upload.
{
 ssh_keys: [{
  name: "work"
  type: "ed25519"
  path: "{{ .User.home }}/.ssh/"
  comment: "levi@work-lenovo"
  interactive: true
 }]
}
