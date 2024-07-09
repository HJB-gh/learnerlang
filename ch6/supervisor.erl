-module(supervisor).
-export([start_link/2, stop/1]).
-export([init/1]).

start_link(Name, ChildSpecList) ->
  register(Name, spawn_link(supervisor, init, [ChildSpecList])), ok.

init(ChildSpecList) ->
  process_flag(trap_exit, true),
  loop(start_children(ChildSpecList)).

start_children([]) -> [];
start_children([{M, F, A} | ChildSpecList]) ->
  %I'm not sure what this 'catch apply' idiom does - look it up
  case (catch apply(M,F,A)) of
    {ok, Pid} ->
      [{Pid, {M,F,A}} | start_children(ChildSpecList)];
    _ ->
      start_children(ChildSpecList)
  end.
    
