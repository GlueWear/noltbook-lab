::  noltbook-lab -- minimal reference plugin for Noltbook app artifacts.
::
::  Serves one full app page, the same page as an embedded artifact surface,
::  a Noltbook manifest, and a tiny authenticated endpoint used to exercise
::  Noltbook's scoped parent proxy.
/+  default-agent, dbug, server
|%
+$  versioned-state  $%([%0 ~])
+$  card  card:agent:gall
--
%-  agent:dbug
=|  [%0 ~]
=*  state  -
^-  agent:gall
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %|) bowl)
++  on-init
  ^-  (quip card _this)
  :_  this
  ~[[%pass /eyre-bind %arvo %e %connect [~ /apps/noltbook-lab] %noltbook-lab]]
++  on-save   !>(state)
++  on-load   |=(=vase `this)
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?+  mark  (on-poke:def mark vase)
      %handle-http-request
    =+  !<([eyre-id=@ta =inbound-request:eyre] vase)
    ?.  authenticated.inbound-request
      :_  this
      %+  give-simple-payload:app:server  eyre-id
      (login-redirect:gen:server request.inbound-request)
    =/  url-tape=tape  (trip url.request.inbound-request)
    =/  path-tape=tape
      =/  q  (find "?" url-tape)
      ?~  q  url-tape
      (scag u.q url-tape)
    ?:  =(path-tape "/apps/noltbook-lab/noltbook.json")
      =/  manifest=@t
        '{"noltbook":1,"title":"Noltbook Lab","summary":"Reference implementation for Noltbook plugin artifacts.","launch":{"href":"/apps/noltbook-lab","target":"embedded"},"artifact":{"label":"Lab Card","href":"/apps/noltbook-lab/embed"},"actions":[{"id":"open","kind":"open","label":"Open Lab","href":"/apps/noltbook-lab","target":"embedded"}]}'
      =/  =simple-payload:http
        :-  [200 ~[['content-type' 'application/json']]]
        `(as-octs:mimes:html manifest)
      [(give-simple-payload:app:server eyre-id simple-payload) this]
    ?:  =(path-tape "/apps/noltbook-lab/api/ping")
      =/  pong=@t  '{"ok":true,"source":"%noltbook-lab"}'
      =/  =simple-payload:http
        :-  [200 ~[['content-type' 'application/json']]]
        `(as-octs:mimes:html pong)
      [(give-simple-payload:app:server eyre-id simple-payload) this]
    =/  html-path=path
      :*  (scot %p our.bowl)
          q.byk.bowl
          (scot %da now.bowl)
          /lib/noltbook-lab/index/html
      ==
    =/  html-bytes=octs  (as-octs:mimes:html .^(@ %cx html-path))
    =/  =simple-payload:http
      :-  [200 ~[['content-type' 'text/html; charset=utf-8']]]
      `html-bytes
    [(give-simple-payload:app:server eyre-id simple-payload) this]
  ==
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?+  wire  (on-arvo:def wire sign-arvo)
      [%eyre-bind ~]
    `this
  ==
++  on-peek   on-peek:def
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?+  path  (on-watch:def path)
      [%http-response @ ~]
    `this
  ==
++  on-leave  on-leave:def
++  on-agent  on-agent:def
++  on-fail   on-fail:def
--
