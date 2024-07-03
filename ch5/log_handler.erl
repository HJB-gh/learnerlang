%log_handler implemented from the book, for testing eman.
-module(log_handler).
-export([init/1, terminate/1, handle_event/2]).

init(File) ->
  {ok, Fd} = file:open(File, write),
  Fd.

terminate(Fd) -> file:close(Fd).

handle_event({Action, Id, Event}, Fd) ->
  {MegaSec, Sec, MicroSec} = now(), %this is apparently deprecated. oh well.
  Args = io:format(Fd, "~w,~w,~w,~w,~w,~p~n",
                   [MegaSec, Sec, MicroSec, Action, Id, Event]),
  %nothing happens with args? Why?
  Fd;

handle_event(_, Fd) ->
  Fd.
