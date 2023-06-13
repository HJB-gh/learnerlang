-module(demo).
-export([double/1]).

%This is a comment, this code is copied from page 40 of O'Reilly's Erlang
%Programming textbook.

double(Value) ->
  times(Value, 2).
times(X,Y) ->
  X*Y.
