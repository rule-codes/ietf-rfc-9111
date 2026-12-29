# ietf-rfc-9111

An independent implementation of IETF RFC 9111. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you build an HTTP cache, or a client that honours caching, and need the RFC 9111 decisions: whether a response may be stored, how long it stays fresh, whether a stored response may be reused, how to revalidate it, and what an unsafe request invalidates.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9111", branch: "main")`
- `.product(name: "IETF RFC 9111", package: "ietf-rfc-9111")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 9111` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_9111

- `IETF.RFC.9111` (enum)
- `IETF.RFC.9111.Cache` (enum)
- `IETF.RFC.9111.Cache.Age` (struct)
- `IETF.RFC.9111.Cache.Age.Coder` (struct)
- `IETF.RFC.9111.Cache.Age.Coder.Failure` (typealias)
- `IETF.RFC.9111.Cache.Age.Coder.Output` (typealias)
- `IETF.RFC.9111.Cache.Age.Error` (enum)
- `IETF.RFC.9111.Cache.Control` (struct)
- `IETF.RFC.9111.Cache.Control.Coder` (struct)
- `IETF.RFC.9111.Cache.Control.Coder.Failure` (typealias)
- `IETF.RFC.9111.Cache.Control.Coder.Output` (typealias)
- `IETF.RFC.9111.Cache.Expires` (struct)
- `IETF.RFC.9111.Cache.Expires.Coder` (struct)
- `IETF.RFC.9111.Cache.Expires.Coder.Failure` (typealias)
- `IETF.RFC.9111.Cache.Expires.Coder.Output` (typealias)
- `IETF.RFC.9111.Cache.Expires.Error` (enum)
- `IETF.RFC.9111.Cache.Freshness` (enum)
- `IETF.RFC.9111.Cache.Freshness.Heuristics` (enum)
- `IETF.RFC.9111.Cache.Invalidation` (enum)
- `IETF.RFC.9111.Cache.Invalidation.Target` (enum)
- `IETF.RFC.9111.Cache.Kind` (enum)
- `IETF.RFC.9111.Cache.ReuseConditions` (enum)
- `IETF.RFC.9111.Cache.ReuseConditions.Decision` (enum)
- `IETF.RFC.9111.Cache.ReuseConditions.Reason` (enum)
- `IETF.RFC.9111.Cache.Storage` (enum)
- `IETF.RFC.9111.Cache.Storage.Eligibility` (enum)
- `IETF.RFC.9111.Cache.Storage.Eligibility.Presence` (enum)
- `IETF.RFC.9111.Cache.Storage.Eligibility.Reason` (enum)
- `IETF.RFC.9111.Cache.Storage.Eligibility.Result` (enum)
- `IETF.RFC.9111.Cache.Storage.Fields` (enum)
- `IETF.RFC.9111.Cache.Validation` (enum)
- `IETF.RFC.9111.Cache.Validation.Result` (enum)
