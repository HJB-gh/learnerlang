%stats_handler module - exercise 5.4
-module(stats_handler).
-export([init/1, terminate/1, handle_event/2]).

%ignore anything passed to the init function, simply return an empty list
%how is input validation supposed to work? Especially with large arrays?
%should I just leave them 'dirty'
init(_Ignored) -> [].

%Tallies being the occurance tally for each Type/Description combination recorded
terminate(Tallies) -> {stats, Tallies}.

%Tallies list structure like [{{Type1, Desc}, n}, {{Type2, Desc}, k}, etc]
handle_event({Type, _id, Desc}, Tallies) ->
  A = lists:keysearch({Type, Desc}, 1, Tallies),
  case A of
    {value,{TDesc, N}} -> 
      lists:keystore(TDesc, 1, Tallies, {TDesc, N+1});
    false ->
      [{{Type, Desc}, 1} | Tallies]
  end
  .
  
