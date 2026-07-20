defmodule SwEx do
  @moduledoc """
  Sliding window rate limiter backed by Redis (Redix).
  """

  @conn :redix

  @lua_script """
  local key = KEYS[1]
  local now = tonumber(ARGV[1])
  local window = tonumber(ARGV[2])
  local limit = tonumber(ARGV[3])
  local ttl = tonumber(ARGV[4])

  -- Remove entries outside the window
  redis.call('ZREMRANGEBYSCORE', key, '-inf', now - window)

  -- Count current entries
  local count = redis.call('ZCARD', key)

  if count < limit then
    redis.call('ZADD', key, now, now)
    redis.call('EXPIRE', key, ttl)
    return {1, limit - count - 1}
  else
    return {0, 0}
  end
  """

  @doc """
  Check whether `key` is allowed under a sliding window.

  Uses the supervised Redix connection named `:redix`.
  """
  def limit(key, limit, window_size) do
    now = System.system_time(:millisecond)
    redis_key = "sliding:#{key}"
    ttl = div(window_size, 1000) + 1

    case Redix.command(@conn, ["EVAL", @lua_script, 1, redis_key, now, window_size, limit, ttl]) do
      {:ok, [1, remaining]} -> {:allow, remaining}
      {:ok, [0, _]} -> {:deny, 0}
      {:error, _} -> {:allow, limit}
    end
  end
end
