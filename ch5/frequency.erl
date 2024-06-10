%module copied from chapter 5, to be modded as per exercise 5.2
-module(frequency).
-export([start/0, stop/0, allocate/0, deallocate/1, dumpallocs/0]).
-export([init/0]).

%Three things todo from the exercise. page 138.
%1 Ensure that only the client who allocated a frequency is allowed to
%  deallocate it.
%2 Make sure that deallocating an unallocated frequency doesn't crash the
%  server.
%3 Make sure the server will only stop if no frequencies are alloc'd - DONE
%4 Limit the number of allocatable frequencies per client to 3 - DONE
%Erlang lists functions should be helpful here.

%start and init functions create an initialize the server

start() -> 
  register(frequency, spawn(frequency, init, [])).%why the ufck does register return true?

init() ->
  Freqs = {get_frequencies(), []},
  loop(Freqs).

%hard coded :(
get_frequencies() -> [10, 11, 12, 13, 14, 15].

%client functions

stop()        -> call(stop).
allocate()    -> call(allocate).
deallocate(Freq)  -> call({deallocate, Freq}). 
dumpallocs()  -> call(dumpallocs).

%hide message passing and protocol in functional interface.

call(Message) ->
  frequency ! {request, self(), Message},
  receive
    {reply, Reply} -> Reply
  end.

%Main loop - manage receiving Pids in here?
loop(Frequencies) ->
  receive
    {request, Pid, allocate} ->
      {NewFrequencies, Reply} = allocate(Frequencies, Pid),
      reply(Pid, Reply),
      loop(NewFrequencies);
    {request, Pid, {deallocate, Freq}} ->
      NewFrequencies = deallocate(Frequencies, Freq, Pid),
      reply(Pid, ok),
      loop(NewFrequencies);
    {request, Pid, stop} when length(element(2,Frequencies)) /= 0 ->  
      %don't stop if there's still frequencies allocated 
      reply(Pid, nah),
      loop(Frequencies);
    {request, Pid, stop} when length(element(2,Frequencies)) == 0 ->  
      %stop if there's still frequencies allocated 
      reply(Pid, ok);
    {request, Pid, dumpallocs} ->
      io:fwrite("~p~n", [Frequencies]),
      reply(Pid, ok),
      loop(Frequencies)
  end.

reply(Pid, Reply) ->
  Pid ! {reply, Reply}. 

%I'm not sure what impact the lists functions have on performance. Don't care tbh
%god damn these functions are ugly.
allocate({[], Allocated}, _Pid) ->
  {{[], Allocated}, {error, no_frequency}};
allocate({[Freq | Free], Allocated}, Pid) ->
  %Try to get list of frequencies allocated to Pid.
  %If it exists, stick Freq in it, reply.
  %If it doesn't exist, create it, stick freq in it, reply.
  %What about the three frequency limit?
  A = lists:keysearch(Pid, 1, Allocated),
  case A of 
    {value, {_P, Freqs}} when length(Freqs) >= 3 ->
      {{[Freq | Free], Allocated}, {error, allocation_limit}};
    {value, {_P, Freqs}} when length(Freqs) < 3 ->
      NewFreqs = [Freq | Freqs],
      NewAllocated = lists:keystore(Pid, 1, Allocated, {Pid, NewFreqs}),
      {{Free, NewAllocated}, {ok, Freq}};
    false ->
      NewAllocated = [{Pid, [Freq]} | Allocated],
      {{Free, NewAllocated}, {ok, Freq}}
  end
  .

deallocate({Free, Allocated}, Freq, Pid) ->
  %Check if Freq is valid, rare bit of defensive programming?
  %If Freq is valid continue.
  %If Freq is invalid, return {Free, Allocated}
  A = lists:keysearch(Pid, 1, Allocated),
  case A of 
    {value, {_P, Freqs}} when (length(Freqs) == 1) and (element(1, Freqs) == Freq) ->
      NewAllocated = lists:keydelete(Pid, 1, Allocated),
      {[Freq | Free], NewAllocated};
    {value, {_P, Freqs}} ->
      NewFreqs = lists:delete(Freq, Freqs), 
      %What if the newfreqs is empty? Potential storage leak?
      NewAllocated = lists:keystore(Pid, 1, Allocated, {Pid, NewFreqs}),
      {[Freq | Free], NewAllocated};
    false ->
      {Free, Allocated} %this Pid has nothing alloc'd to it.
  end
  .

