%exercise 4.2, a process ring
-module(ring).
-export([start/3, quit/0, eloop/3, print/0]).

%ringleader technique
start(M, N, Msg) ->
  RLPid = whereis(ringleader),
  case RLPid of 
    undefined -> io:fwrite("starting ring~n"),
                 io:fwrite("registering ringleader~n"),
                 register(ringleader, spawn(ring, eloop, [M, Msg, undefined])),
                 whereis(ringleader) ! {start, N}, %start the rest
                 io:fwrite("ringleader registered~n");
    _Other -> io:fwrite("ringleader is already registered~n")
  end
  .

quit() ->
  %Is the ringleader registered? 
  % Yes -> Tell it to quit.
  % No -> The loop shouldn't need to be quitted
  RLPid = whereis(ringleader),
  case RLPid of 
    undefined -> {error, "ringleader not registered"};
    _Other -> RLPid ! stop
  end,
  unregister(ringleader), ok
  .

print() -> 
  RLPid = whereis(ringleader),
  case RLPid of
    undefined -> {error, "ringleader not registered"};
    _Other -> RLPid ! print
  end
  .

%Next is the pid of the next process in the ring - or, it becomes that after
% the 'start' message is received for the first time
eloop(M, Msg, Next) ->
  receive
    {start, 1} when Next == undefined ->
      eloop(M, Msg, whereis(ringleader)); %base case or ring-of-one case
    {start, N} when Next == undefined -> 
      NPid = spawn(ring, eloop, [M, Msg, undefined]),
      NPid ! {start, N-1},
      eloop(M, Msg, NPid);
    {start, _N} when Next /= undefined ->
      io:fwrite("Error, ring already established~n"),
      eloop(M, Msg, Next);
    print ->
      Next ! print, %dummy, it's a ring, this is an infinite loop.
      mprint(M, Msg),
      eloop(M, Msg, Next);
    stop -> 
      io:fwrite("stopping ~w~n",[self()]),
      Next ! stop,  %I wonder if this will cause race-condition problems?
      true
  end
  .

mprint(0, _Msg) -> 
  ok;
mprint(M, Msg) -> 
  io:fwrite("~p - from ~w, message no. ~B~n",[Msg, self(),M]),
  mprint(M-1, Msg),
  ok
  .

