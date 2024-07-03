%ex 5.3
%It is a very bad idea to leave large gaps of time between working on stuff,
%I always forget where I get to.
-module(eman).
-export([start/2, stop/1]). 
-export([send_event/2, add_handler/3, swap_handlers/3, delete_handler/2, get_data/2]).
-export([init/1]).%Why are we exporting init?
%the handler structure is basically a list of tuples, each tuple consisting of
%the handler module name, and related handler data. This leads to a weird structure
%wherein the handlers don't actually hold onto their own data. This manager does.
start(Name, HandlerList) ->
  register(Name, spawn(eman, init, [HandlerList])), ok.

init(HandlerList) ->
  loop(initialize(HandlerList)).

initialize([]) -> [];
initialize([{Handler, InitData} | Rest]) ->
  [{Handler, Handler:init(InitData)} | initialize(Rest)].

stop(Name) ->
  Name ! {stop, self()},
  receive {reply, Reply} -> Reply end.

terminate([]) -> [];
terminate([{Handler, Data} | Rest]) ->
  [{Handler, Handler:terminate(Data)}|terminate(Rest)].

%
% Client functions
%

add_handler(Name, Handler, InitData) ->
  call(Name, {add_handler, Handler, InitData}).

delete_handler(Name, Handler) ->
  call(Name, {delete_handler, Handler}).

get_data(Name, Handler) ->
  call(Name, {get_data, Handler}).

send_event(Name, Event) ->
  call(Name, {send_event, Event}).

swap_handlers(Name, OldHandler, NewHandler) ->
  call(Name, {swap, OldHandler, NewHandler}).

%
% end Client functions
%

%
% Message handling functions, feels like it's abusing the pattern matching?
% Remember: LoopData is the list of event handlers.
%
handle_msg({add_handler, Handler, InitData}, LoopData) ->
  {ok, [{Handler, Handler:init(InitData)} | LoopData]};

handle_msg({delete_handler, Handler}, LoopData) ->
  case lists:keysearch(Handler, 1, LoopData) of
    false ->
      {{error, instance}, LoopData};
    {value, {Handler, Data}} ->
      Reply = {data, Handler:terminate(Data)},
      NewLoopData = lists:keydelete(Handler, 1, LoopData),
      {Reply, NewLoopData}
  end;

handle_msg({get_data, Handler}, LoopData) ->
  case lists:keysearch(Handler, 1, LoopData) of
    false                     -> {{error, instance}, LoopData};
    {value, {Handler, Data}}  -> {{data, Data}, LoopData}
  end;

handle_msg({send_event, Event}, LoopData) ->
  {ok, event(Event, LoopData)};

handle_msg({swap, OldHandler, NewHandler}, LoopData) ->
  %check if OldHandler is actually even in the list
  case lists:keyseach(OldHandler, 1, LoopData) of
    false 
      -> {{error, instance}, LoopData};
    {value, {OldHandler, Data}} ->
      T = OldHandler:terminate(Data),
      NewLoopData = lists:keydelete(OldHandler, 1, LoopData),
      {ok, [{NewHandler, NewHandler:init(T)} | NewLoopData]}
  end.

event(_Event, []) -> [];
event(Event, [{Handler, Data} | Rest]) ->
  [{Handler, Handler:handle_event(Event, Data)} | event(Event, Rest)]. 

%
% end Message handling functions
%

%
% structural(?) functions
%

call(Name, Msg) ->
  %needs sanity checking around 'Name'
  Name ! {request, self(), Msg},
  receive {reply, Reply} -> Reply end. %add timeout?
 
reply(To, Msg) ->
  To ! {reply, Msg}.

loop(State) ->
  receive
    {request, From, Msg} ->
      {Reply, NewState} = handle_msg(Msg, State),
      reply(From, Reply),
      loop(NewState);
    {stop, From} ->
      reply(From, terminate(State))
  end.
