-module(db).
-export([new/0, destroy/1, write/3, delete/2, read/2, match/2]).

new() ->
  [].

destroy(Db) ->
  ok.

write(Key, Element, Db) when length(Db) == 0 ->
  [{Key, Element}];

%not very efficient, just traverse the list until you find the element or not.
write(Key, Element, Db) ->
  %Element should update if key exists
  %Otherwise insert at the end of the list
  [H | T] = Db,
  case (Key == element(1, H)) of
    true -> [{Key, Element} | T];
    false -> [H | write(Key, Element, T)]
  end.

delete(Key, Db) when length(Db) == 0 ->
  [];

%kind of like the write function but not.
delete(Key, Db) ->
  [H | T] = Db,
  case (Key == element(1, H)) of
    true -> T;
    false -> [H | delete(Key, T)]
  end.

read(Key, Db) when length(Db) == 0 ->
  {error, instance};

read(Key, Db) ->
  [H | T] = Db,
  case (Key == element(1, H)) of
    true -> {ok, element(2, H)};
    false -> read(Key, T)
  end.

%should I be pattern matching against the empty list?
match(Element, Db) when length(Db) == 0 ->
  []; 
  
match(Element, Db) ->
  [H | T] = Db,
  case(Element == element(2, H)) of
    true -> [element(1, H) | match(Element, T)];
    false -> match(Element, T)
  end.
  
