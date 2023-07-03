-module(db_lists).
-export([new/0, destroy/1, write/3, delete/2, read/2, match/2]).
%exercise 3.7 - reimplement that toy database using the lists module instead
%               of writing the functions from scratch
new() ->
  [].

destroy(Db) ->
  ok.

write(Key, Element, []) ->
  [{Key, Element}];

%not very efficient, just traverse the list until you find the element or not.
write(Key, Element, [H | T]) ->
  %Element should update if key exists
  %Otherwise insert at the end of the list
  case (Key == element(1, H)) of
    true -> [{Key, Element} | T];
    false -> [H | write(Key, Element, T)]
  end.

delete(Key, []) ->
  [];

%kind of like the write function but not.
delete(Key, [H | T]) ->
  case (Key == element(1, H)) of
    true -> T;
    false -> [H | delete(Key, T)]
  end.

read(Key, []) ->
  {error, instance};

read(Key, [H | T]) ->
  case (Key == element(1, H)) of
    true -> {ok, element(2, H)};
    false -> read(Key, T)
  end.

%should I be pattern matching against the empty list?
match(Element, []) ->
  []; 
  
match(Element, [H | T]) ->
  case(Element == element(2, H)) of
    true -> [element(1, H) | match(Element, T)];
    false -> match(Element, T)
  end.
  
