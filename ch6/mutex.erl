%Copied from chapter 5 in the book, to be used for exercise 6.2
-module(mutex).
-export([start/0, stop/0]).
-export([wait/0, signal/0]).
-export([init/0]).
%what's with this collection of exports?

start() ->
  %This should be checking for registered processes called mutex before
  %calling register.
  register(mutex, spawn(?MODULE, init, [])).

stop() ->
  mutex ! stop.

wait() ->
  mutex ! {wait, self()},
  receive ok -> ok end.

signal() ->
  mutex ! {signal, self()}, ok.

init() ->
  process_flag(trap_exit, true), %lets me treat exits like messages
  free().

free() ->
  receive
    {wait, Pid} ->
      %try catch link here, using Pid
      Pid ! ok,
      busy(Pid);
    stop ->
      terminate()
  end.

busy(Pid) -> %Interesting use of pattern matching here.
  receive
    {signal, Pid} ->
      free()
    %handle EXIT message here.
  end.

terminate() ->
  receive
    {wait, Pid} ->
      exit(Pid, kill),
      terminate()
  after
    0 -> ok
  end.

