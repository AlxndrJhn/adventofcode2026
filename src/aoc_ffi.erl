-module(aoc_ffi).
-export([get_env/1]).

%% The value of environment variable Name, or {error, nil} if it is not set.
get_env(Name) ->
    case os:getenv(unicode:characters_to_list(Name)) of
        false -> {error, nil};
        Value -> {ok, unicode:characters_to_binary(Value)}
    end.
