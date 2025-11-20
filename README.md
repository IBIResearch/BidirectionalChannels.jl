# BidirectionalChannels

[![Build Status](https://github.com/YourOrg/BidirectionalChannels.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/nHackel/BidirectionalChannels.jl/actions/workflows/CI.yml?query=branch%3Amain)

[![codecov.io](http://codecov.io/github/YourOrg/BidirectionalChannels.jl/coverage.svg?branch=main)](http://codecov.io/github/nHackel/BidirectionalChannels.jl?branch=main)

This package provides a lightweight, duplex channel abstraction for task-to-task communication. A `BidirectionalChannel` represents one endpoint; constructing a second `BidirectionalChannel` from the first yields the opposite endpoint that shares the same underlying channels.

## Installation

Within Julia, use the package manager:
```julia
using Pkg
Pkg.add("BidirectionalChannels")
```

## Usage

Create an endpoint and its opposite, then exchange messages from both sides:
```julia
using BidirectionalChannels

# Create endpoint A with buffer size 2
A = BidirectionalChannel{Int}(2)

# Create the opposite endpoint B (shares A's underlying channels)
B = BidirectionalChannel(A)

# Two tasks exchanging messages
tA = @async begin
    put!(A, 1)                # A -> B
    val_from_B = take!(A)     # A <- B
    @info "A received" val_from_B
end

tB = @async begin
    val_from_A = take!(B)     # B <- A
    @info "B received" val_from_A
    put!(B, 42)               # B -> A
end

# Wait until A's inbound channel has data or closes
wait(A)

# Close both directions
close(A)
close(B)
```

You can choose a different channel implementation (must subtype `AbstractChannel{T}`) and set buffer size:
```julia
A = BidirectionalChannel{String}(32, Channel)
B = BidirectionalChannel(A)
```

### Interface

- `take!(bi)` reads from the inbound side.
- `put!(bi, value)` writes to the outbound side.
- `isready(bi)` checks inbound readiness.
- `isfull(bi)` checks outbound fullness.
- `isopen(bi)` checks that both directions are open.
- `wait(bi)` waits on inbound readiness/closure.
- `close(bi)` closes both directions.

Note: `BidirectionalChannel(existing)` is the canonical way to create the opposite endpoint; additional peers will share the same channels and coordinate via the same buffers.