module BidirectionalChannels

using wait, take!, put!, isready, isfull, isopen, close, eltype, wait

"""
BidirectionalChannels.jl — Duplex communication via paired channels.

Provides `BidirectionalChannel{T}` endpoints where `take!` reads from `in` and `put!` writes to `out`.
Constructing a new endpoint from an existing one swaps directions and shares the same underlying channels.
"""
module_doc = nothing  # placeholder to attach module docstring

export BidirectionalChannel

"""
    BidirectionalChannel{T, C}

Endpoint for bidirectional communication of elements of type `T`.

Fields:

- `in::C{T}`: inbound channel used by `take!`
- `out::C{T}`: outbound channel used by `put!`

Create endpoints with `BidirectionalChannel{T}(sz::Integer=0, channelT=Channel)` or
create the opposite endpoint with `BidirectionalChannel(existing)`.
"""
struct BidirectionalChannel{T, C <: AbstractChannel{T}}
    in::C{T}
    out::C{T}
end

"""
    BidirectionalChannel{T}(sz::Integer=0, channelT=Channel)

Create a `BidirectionalChannel{T}` endpoint with buffer size `sz`. `channelT` must be a channel
type supporting the constructor `channelT{T}(sz)`. The created endpoint has separate inbound (`in`)
and outbound (`out`) channels.
"""
function BidirectionalChannel{T}(sz::Integer = 0, channelT =  Channel) where {T}
    in = channelT{T}(sz)
    out = channelT{T}(sz)
    return BidirectionalChannel(in, out)
end

"""
    BidirectionalChannel{T}(bi::BidirectionalChannel{T})

Create the opposite endpoint for `bi` by swapping inbound/outbound channels.
Both endpoints share the same underlying channels.
"""
function BidirectionalChannel{T}(biChannel::BidirectionalChannel{T}) where {T}
    in = outChannel(biChannel)
    out = inChannel(biChannel)
    return BidirectionalChannel(in, out)
end

"""
    BidirectionalChannel(bi::BidirectionalChannel{T})

Convenience constructor that infers `T` and returns the opposite endpoint for `bi`.
Equivalent to `BidirectionalChannel{T}(bi)`.
"""
BidirectionalChannel(biChannel::BidirectionalChannel{T}) where {T} = BidirectionalChannel{T}(biChannel)

inChannel(biChannel::BidirectionalChannel) = biChannel.in
outChannel(biChannel::BidirectionalChannel) = biChannel.out

"""
    take!(bi::BidirectionalChannel{T}) -> T

Receive and remove the next value from `bi`'s inbound channel.
Blocks if empty until data is available or the channel is closed.
"""
take!(biChannel::BidirectionalChannel{T}) where {T} = take!(inChannel(biChannel))

"""
    put!(bi::BidirectionalChannel{T}, value::T)

Send `value` to `bi`'s outbound channel.
Blocks if the outbound buffer is full. Throws if the channel is closed.
"""
put!(biChannel::BidirectionalChannel{T}, value::T) where {T} = put!(outChannel(biChannel), value)

"""
    isready(bi::BidirectionalChannel) -> Bool

Return `true` if `bi`'s inbound channel has a value ready to be taken.
"""
isready(biChannel::BidirectionalChannel) = isready(inChannel(biChannel))

"""
    isfull(bi::BidirectionalChannel) -> Bool

Return `true` if `bi`'s outbound channel is at capacity.
"""
isfull(biChannel::BidirectionalChannel) = isfull(outChannel(biChannel))

"""
    isopen(bi::BidirectionalChannel) -> Bool

Return `true` if both inbound and outbound channels of `bi` are open.
"""
isopen(biChannel::BidirectionalChannel) = isopen(inChannel(biChannel)) && isopen(outChannel(biChannel))

"""
    close(bi::BidirectionalChannel)

Close both inbound and outbound channels of `bi`. Safe to call multiple times.
"""
function close(biChannel::BidirectionalChannel)
    close(biChannel.in)
    close(biChannel.out)
end

"""
    eltype(::Type{BidirectionalChannel{T}}) -> T

Return the element type carried by the channels of this endpoint.
"""
eltype(::Type{BidirectionalChannel{T}}) where {T} = T

"""
    wait(bi::BidirectionalChannel{T})

Block the current task until `bi`'s inbound channel is ready or closed.
"""
wait(biChannel::BidirectionalChannel{T}) where {T} = wait(inChannel(biChannel))

end