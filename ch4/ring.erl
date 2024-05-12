%exercise 4.2, a process ring
-module(ring).
-export([start/3, quit/0]).

%Making problems for myself.
start(M, 0, Msg) ->
%better hope ringleader's registration worked.
  RLPid = whereis(ringleader),
  case RLPid of
    undefined -> io:fwrite("you want to start a 0 member ring?~n");
    _Other -> spawn(ring, eloop, [M, Msg, RLPid])
  end;
%Should I use a 'ringleader' process?
start(M, N, Msg) ->
  RLPid = whereis(ringleader),
  case RLPid of 
    undefined -> io:fwrite("registering ringleader~n"),
                 register(ringleader, spawn(ring, eloop, [M, Msg, start(M, N-1, Msg)])),
                 io:fwrite("ringleader registered~n");
    _Other -> io:fwrite("starting chainmember~n"),
              spawn(ring, eloop, [M, Msg, start(M, N-1, Msg)])
  end
  .


quit() ->
  %Is the ringleader registered? 
  % Yes -> Tell it to quit.
  % No -> The loop shouldn't need to be quitted
  RLPid = whereis(ringleader),
  case RLPid of 
    undefined -> {error, "ringleader not registered"};
    _Other -> ringleader ! stop
  end,
  unregister(ringleader), ok
  .

%Next is the pid of the next process in the ring
eloop(M, Msg, Next) ->
  receive
    print ->
      io:fwrite("~p~n",[Msg]),
      eloop(M, Msg, Next);
    stop -> 
      io:fwrite("stopping ~w~n",[self()]),
      Next ! stop,  
      true
  end
  .
