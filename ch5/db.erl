%exercise 5-1. Database in recursive loop data
-module(db).
-export([start/0, stop/0, write/2, delete/1, read/1, match/1]).
-export([init/0]).

%boilerplate for now, fleshed out tomorrow?
start() -> 
  Pid = whereis(muh_db),
  case Pid of
    undefined -> register(muh_db, spawn(db, init, [])), ok;
    _Other -> io:fwrite("dbloop already waiting.~n")
  end.

%'information hiding' function - lets me avoid exporting dbloop.
init() -> dbloop([]).

stop() ->
  Pid = whereis(muh_db),
  case Pid of
    undefined -> {error, not_started};
    _Other -> Pid ! {self(), stop}, ok %not sure of this is where 'ok' should come from
  end.

%the write, delete, read, match functions are just 'interfaces'. See the 
% unexported recursors below for actual functionality
write(Key, Element) ->
  Pid = whereis(muh_db),
  case Pid of
    undefined -> {error, not_started};
    _Other -> Pid ! {self(), write, Key, Element}, ok 
  %receive and timeout clause here for handling bad writes? Who cares?
  end.

delete(Key) -> ok.

read(Key) -> {error, not_implemented}.

match(Element) -> {error, not_implemented}.

dbloop(D) ->
  receive
    {From, stop} -> 
      unregister(muh_db), 
      io:fwrite("~p sent 'stop' command~n", [From]),
      io:fwrite("stopping~n");
    {From, write, Key, Element} -> %type checking for K? Try catch? Who cares? 
      %This is untested
      NewD = write_recursor(D, Key, Element),
      dbloop(NewD);  
    {From, delete, Key} ->
      ok;
    Eh -> io:fwrite("What?"), ok
  end.

%D is the existing database (a list of tuples).
%K is the target key.
%E is the value to store.
write_recursor([], Key, Element) -> [{Key, Element}]; %base case
write_recursor(D, Key, Element) ->
  %Elementlement should update if key exists
  %Otherwise insert at the end of the list
  [H | T] = D,
  case (Key == element(1, H)) of
    true -> [{Key, Element} | T];
    false -> [H | write_recursor(T, Key, Element)]
  end.
 
 
