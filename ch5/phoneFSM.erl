%ex 5.5 - phone FSM.
%A tail-recursive function for each for the states (Ringing, Dial, Connected, Idle)
%Actions (state transitions) implemented as function calls, 
%events represented as messages
%I don't think I really understand how to do this? How are we supposed to test this?
%I really wish they'd covered testing before this stuff.
-module(phoneFSM).
-export([start/0, stop/0]).
-export([pickup/0, putdown/0, dial/1]).
%Do i need to review the 'shell' section of the book to test this?
%I will be coming back to this one
%idle and ringing number implemented from book
idle() ->
  receive
    {Number, incoming} ->
      start_ringing(),
      ringing(Number);
    off_hook ->
      start_tone(),
      dial() %For some reason dial takes no args in the book.
  end
  .

ringing(Number) ->
  receive
    {Number, other_on_hook} ->
      stop_ringing(),
      idle();
    {Number, off_hook} ->
      stop_ringing(),
      connected(Number)
  end.

connected(Number) ->
  %we're just going to pretend that audio is being transmitted here
  receive
    other_on_hook ->
      idle();
    on_hook ->
      idle();
  end
  .

dial() ->
  receive
    {Number, dial_this} ->
      dialling(Number).
    on_hook ->
      idle();
  end
  .

%How do we actually model a connection process?
dialling(Number) -> ok.
    

%Functions that the reader is to fill out, with what? Who knows.
start_ringing() -> ok.
start_tone()  -> ok. 
stop_ringing() -> ok.

