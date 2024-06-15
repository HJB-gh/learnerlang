%module copied from chapter 5, to be modded as per exercise 5.2
-module(frequency).
-export([start/0, stop/0, allocate/0, deallocate/1, dumpallocs/0]).
-export([init/0]).

%Three things todo from the exercise. page 138.
%1 Ensure that only the client who allocated a frequency is allowed to
%  deallocate it. - not sure how to check this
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
  loop(Freqs),
  ok.

%hard coded :(
get_frequencies() -> [10, 11, 12, 13, 14, 15].

%client functions

stop()        -> call(stop).
allocate()    -> call(allocate).
deallocate(Freq)  -> call({deallocate, Freq}). 
dumpallocs()  -> call(dumpallocs).

%hide message passing and protocol in functional interface.
%dumbass
call(Message) ->
  Pid = whereis(frequency),
  case Pid of
    undefined -> {error, not_started};
    _Other -> Pid ! {request, self(), Message},
      receive
        {reply, Reply} -> Reply
      after 
        5000 -> {error, timeout}
      end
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
      io:fwrite("~w~n", [Frequencies]),
      reply(Pid, ok),
      loop(Frequencies)
  end.

reply(Pid, Reply) ->
  Pid ! {reply, Reply}. 

%I'm not sure what impact the lists functions have on performance. Don't care tbh
%allocate is an ugly function but it works.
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

%deallocate is an ugly function and it doesn't work.
%nothing allocated
deallocate({Free, []}, _F, _P) -> {Free, []};
%something allocated
deallocate({Free, Allocated}, Freq, Pid) ->
  %Check if Freq is valid, rare bit of defensive programming?
  A = lists:keyfind(Pid, 1, Allocated),
  case A of 
    {_, Freqs} when (length(Freqs) == 1) and (hd(Freqs) == Freq) -> 
      {[Freq | Free], lists:keydelete(Pid, 1, Allocated)};
    {_, Freqs} when (length(Freqs) == 1) and (hd(Freqs) /= Freq) -> 
      {Free, Allocated}; %make no change
    {_, Freqs} when length(Freqs) /= 1 ->
      %nested case statements suck
      B = lists:member(Freq,Freqs),
      case B of
        true -> {[Freq | Free], 
                  lists:keystore(Pid, 1, Allocated, {Pid, lists:delete(Freq, Freqs)})};
        false -> {Free, Allocated} %pid has something alloc'd to it, but not Freq.
      end;
    false -> {Free, Allocated} %pid had nothing alloc'd to it.
  end
  .

