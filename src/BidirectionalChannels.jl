module BidirectionalChannels

export BidirectionalChannel
struct BidirectionalChannel{T, C <: AbstractChannel{T}}
    in::C{T}
    out::C{T}
end

function BidirectionalChannel{T}(sz::Integer = 0, channelT =  Channel) where {T}
    in = channelT{T}(sz)
    out = channelT{T}(sz)
    return BidirectionalChannel(in, out)
end

function BidirectionalChannel{T}(biChannel::BidirectionalChannel{T}) where {T}
    in = outChannel(biChannel)
    out = inChannel(biChannel)
    return BidirectionalChannel(in, out)
end

BidirectionalChannel(biChannel::BidirectionalChannel{T}) where {T} = BidirectionalChannel{T}(biChannel)

inChannel(biChannel::BidirectionalChannel) = biChannel.in
outChannel(biChannel::BidirectionalChannel) = biChannel.out

take!(biChannel::BidirectionalChannel{T}) where {T} = take!(inChannel(biChannel))
put!(biChannel::BidirectionalChannel{T}, value::T) where {T} = put!(outChannel(biChannel), value)

isready(biChannel::BidirectionalChannel) = isready(inChannel(biChannel))
isfull(biChannel::BidirectionalChannel) = isfull(outChannel(biChannel))
isopen(biChannel::BidirectionalChannel) = isopen(inChannel(biChannel)) && isopen(outChannel(biChannel))
function close(biChannel::BidirectionalChannel)
    close(biChannel.in)
    close(biChannel.out)
end

eltype(::Type{BidirectionalChannel{T}}) where {T} = T

wait(biChannel::BidirectionalChannel{T}) where {T} = wait(inChannel(biChannel))


end
