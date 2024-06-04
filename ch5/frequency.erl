%module copied from chapter 5, to be modded as per exercise 5.2
-module(frequency).
-export([start/0, stop/0, allocate/0, deallocate/1]).
-export([init/0]).

%start and init functions create an initialize the server

start() -> 
  register(frequency, spawn(frequency, init, [])). %why the ufck does register return true?

init() ->
  Freqs = {get_frequencies(), []},
  loop(Freqs).

%hard coded :(
get_frequencies() -> [10, 11, 12, 13, 14, 15].

%client functions

stop()        -> call(stop).
allocate()    -> call(allocate).
deallocate(Freq)  -> call({deallocate, Freq}). 

%hide message passing and protocol in functional interface.

call(Message) ->
  frequency ! {request, self(), Message},
  receive
    {reply, Reply} -> Reply
  end.

%Main loop
loop(Frequencies) ->
  receive
    {request, Pid, allocate} ->
      {NewFrequencies, Reply} = allocate(Frequencies, Pid),
      reply(Pid, Reply),
      loop(NewFrequencies);
    {request, Pid, {deallocate, Freq}} ->
      NewFrequencies = deallocate(Frequencies, Freq),
      reply(Pid, ok),
      loop(NewFrequencies);
    {request, Pid, stop} when length(element(2,Frequencies)) /= 0 ->  
      %don't stop if there's still frequencies allocated 
      reply(Pid, nah),
      loop(Frequencies);
    {request, Pid, stop} when length(element(2,Frequencies)) == 0 ->  
      %don't stop if there's still frequencies allocated 
      reply(Pid, ok)
  end.

%why does this need to be it's own function?
reply(Pid, Reply) ->
  Pid ! {reply, Reply}. 

%these nested structures and the radical difference between allocate/0 and allocate/2
%strike me as really ugly.
allocate({[], Allocated}, _Pid) ->
  {{[], Allocated}, {error, no_frequency}};
allocate({[Freq | Free], Allocated}, Pid) ->
  {{Free, [{Freq, Pid} | Allocated]}, {ok, Freq}}.

%same goes for deallocate
%I should remember the lists:keydelete function for later.
deallocate({Free, Allocated}, Freq) ->
  NewAllocated=lists:keydelete(Freq, 1, Allocated),
  {[Freq | Free], NewAllocated}.

