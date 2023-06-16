-module(unsafe).
-export(unsafe/1).
%this won't even compile - because of the way Y is used.
unsafe(X) ->
  case X of
    one -> Y = true;
    _   -> Z = two
  end,
  Y.


