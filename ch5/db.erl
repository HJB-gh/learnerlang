%exercise 5-1. Database in recursive loop data
-module(db).
-export([start/0, stop/0, write/2, delete/1, read/1, match/1]).

%boilerplate for now, fleshed out tomorrow?
start() -> ok.

stop() -> ok.

write(Key, Element) -> ok.

delete(Key) - > ok.

read(Key) -> {error, not_implemented}.

match(Element) -> {error, not_implemented}.

