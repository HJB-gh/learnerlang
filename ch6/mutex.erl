%Copied from chapter 5 in the book, to be used for exercise 6.2
%I really have no good way of testing this, I would need to start a couple
%of different processes to queue for the mutex, then variously crash/exit them
%with the mutex program in different states
-module(mutex).
-export([start/0, stop/0]).
-export([wait/0, signal/0]).
-export([init/0]).
%what's with this collection of exports?

start() ->
  Pid = whereis(mutex),
  case Pid of
    undefined -> register(mutex, spawn(?MODULE, init, [])), ok;
    %what is this ?MODULE thing? Look this up later
    _Other -> io:fwrite("mutex already waiting.~n")
  end.

stop() ->
  %should be looking for pid here as well.
  mutex ! stop.

wait() ->
  %and here.
  mutex ! {wait, self()},
  receive ok -> ok end.

signal() ->
  %and here.
  mutex ! {signal, self()}, ok.

init() ->
  process_flag(trap_exit, true), %lets me treat exits like messages
  free().

free() ->
  receive
    {wait, Pid} ->
      %try catch link here, using Pid
      %try catch is found on page 70
      %I've got no idea how to test this properly
      try link(Pid) of
        _Whatever -> Pid ! ok,
                     busy(Pid)
      catch
        _:_ -> io:fwrite("welp.~n"),
               free()
      end;
    stop ->
      terminate()
  end.

busy(Pid) -> 
  receive
    {signal, Pid} ->
      unlink(Pid), %should be try/catched?
      %clean up message queue
      receive
        {'EXIT', Pid, _} -> true
      after 
        0 -> true
      end,
      free();
    %handle EXIT message here. - just in case the linked process crashes.
    {'EXIT', Pid, R} -> 
      io:fwrite("EXIT signal received: ~p~n",[R]),
      free()
  end.

terminate() ->
  receive
    {wait, Pid} ->
      exit(Pid, mutex_is_kill),
      terminate()
    {'EXIT', _Pid, _} ->
      terminate()
  after
    0 -> ok
  end.

