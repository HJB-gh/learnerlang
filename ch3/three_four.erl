-module(three_four).
-export([new/0, destroy/1, write/3, delete/2, read/2, match/2]).

new() ->
  [].

destroy(Db) ->
  ok.

write(Key, Element, Db) when length(Db) == 0 ->
  [{Key, Element}];

write(Key, Element, Db) ->
  %Element should update if key exists
  %Otherwise insert at the end of the list
  %This isn't tail recursive, bad performance
  [H | T] = Db,
  case (Key == element(1, H)) of
    true -> [{Key, Element} | T];
    false -> [Db | write(Key, Element, T)]
  end.

delete(Key, Db) ->
  asdf.

read(Key, Db) ->
  asdf.

match(Element, Db) ->
  asdf.
