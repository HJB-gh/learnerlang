-module(db_lists).
-export([new/0, destroy/1, write/3, delete/2, read/2, match/2]).
%exercise 3.7 - reimplement that toy database using the lists module instead
%               of writing the functions from scratch
new() -> [].

destroy(Db) -> ok.

write(Key, Element, []) -> [{Key, Element}];
write(Key, Element, Db) -> lists:keystore(Key, 1, Db, {Key, Element}).

delete(_Key, []) -> [];
delete(Key, Db) -> lists:keydelete(Key, 1, Db).

read(Key, Db) ->
  T = lists:keyfind(Key, 1, Db),
  case (T == false) of
    true -> {error, instance};
    false -> {ok, element(2,T)}
  end.

%should I be pattern matching against the empty list?
match(Element, []) ->
  []; 
  
match(Element, [H | T]) ->
  case(Element == element(2, H)) of
    true -> [element(1, H) | match(Element, T)];
    false -> match(Element, T)
  end.
  
