%exercise 5-1. Database in recursive loop data
-module(db).
-export([start/0, stop/0, write/2, delete/1, read/1, match/1, tdump/0]).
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
%These interface functions could probably be refactored into a much nicer
%structure with less code repetition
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

tdump() ->
  Pid = whereis(muh_db),
  case Pid of
    undefined -> {error, not_started};
    _Other -> Pid ! {self(), tdump}, ok
  end.

delete(Key) -> 
  Pid = whereis(muh_db),
  case Pid of
    undefined -> {error, not_started};
    _Other -> Pid ! {self(), delete, Key}, ok
  end.

read(Key) -> 
  Pid = whereis(muh_db),
  case Pid of
    undefined -> {error, not_started};
    _Other -> Pid ! {self(), read, Key},
              receive
                {reply, R} -> R
              after
                5000 -> {error, timeout}
              end
  end.

match(Element) -> 
  Pid = whereis(muh_db),
  case Pid of
    undefined -> {error, not_started};
    _Other -> Pid ! {self(), match, Element},
              receive
                {reply, R} -> R
              after
                5000 -> {error, timeout}
              end
  end.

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
      NewD = del_recursor(D, Key),
      dbloop(NewD);
    {From, read, Key} -> 
      Response = read_recursor(D, Key),
      From ! {reply, Response},
      dbloop(D);
    {From, tdump} -> %dugging, dumps entire D as a string
      io:fwrite("~p~n", [D]),
      dbloop(D);
    {From, match, Element} -> 
      Response = match_recursor(D, Element),
      From ! {reply, Response},
      dbloop(D);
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
 
del_recursor([], Key) -> [];
del_recursor(D, Key) ->
  [H | T] = D,
  case (Key == element(1, H)) of
    true -> T;
    false -> [H | del_recursor(T, Key)]
  end.

read_recursor([], Key) -> {error, instance};
read_recursor(D, Key) ->
  [H | T] = D,
  case (Key == element(1, H)) of
    true -> {ok, H};
    false -> read_recursor(T, Key)
  end.

match_recursor([], Element) -> []; 
match_recursor(D, Element) ->
  [H | T] = D,
  case(Element == element(2, H)) of
    true -> [element(1, H) | match_recursor(T, Element)];
    false -> match_recursor(T, Element)
  end.
 
