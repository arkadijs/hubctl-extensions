# Command: `hubctl stack set`

Set stack by it's name as a current.

Example

```bash
hubctl stack ls
# ACTIVE  STACK
# *       abc.example.com
#         cde.example.com

hubctl stack set "cde.example.com"

hubctl stack ls
# ACTIVE  STACK
#         abc.example.com
# *       cde.example.com
```

## See also

* [`hubctl stack init`](hubctl-stack-init.md)
* [`hubctl stack configure`](hubctl-stack-configure.md)
* [`hubctl stack ls`](hubctl-stack-ls.md)
* [`hubctl stack unconfigure`](hubctl-stack-unconfigure.md)
