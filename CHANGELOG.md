Release notes are on [GitHub Releases](https://github.com/satee-dev/satee-openfeature-provider-ruby/releases).

## 0.4.0

### Added

- **Targeting rules.** A flag with rules is on, with the reason `TARGETING_MATCH`, for the users whose attribute "is
  one of" or "contains" one of a rule's values. Everyone else gets the flag's rollout, or `off` with the reason
  `DEFAULT` if it has none. Pass attributes such as `plan` or `groups` in the evaluation context; see the README for an
  example.
- Values are compared as exact strings. A number or a symbol never matches, so pass it with `to_s`. An attribute of any
  type never causes an error.
- `PROVIDER_CONFIGURATION_CHANGED` also names an enabled flag whose targeting rules changed, were added or were removed.

### Changed

- **Reads the `/v3/` flag file** instead of `/v2/`. Releases before this one keep working on the files they read, but
  don't see the rules. 0.3 reads `/v2/`, where a flag with rules is rolled out to the same share, or off for everyone if
  it has no rollout. 0.2 and earlier read `/v1/`, where it is off for everyone.

Passes the Satee provider conformance suite v0.8.0.

## 0.3.1

### Changed

- The gem's homepage and documentation links point to the [Satee docs](https://satee.dev/docs/ruby/). The source
  code, issues and release notes stay on GitHub.

## 0.3.0

### Added

- **Percentage rollouts.** A flag rolled out to a share of users is on for the targeting keys whose bucket is below
  the share, with the reason `TARGETING_MATCH`. Buckets come from the flag key and the targeting key, so a user gets
  the same answer every time, in every process and every Satee provider, each flag buckets on its own, and raising the
  share keeps everyone who already had the flag. A rollout is close to N% of users, not exactly N%.
- Without a targeting key, or with an empty one or one that is not a string, a rolled-out flag returns `false`, the
  `off` variant, with the reason `DEFAULT` and no error code, so a caller's default can't turn the rollout on for
  every keyless request. Pass `targeting_key` in the evaluation context; see the README for a Rails example.
- `PROVIDER_CONFIGURATION_CHANGED` also names an enabled flag whose rollout share changed, or that was rolled out or
  whose rollout ended.

### Changed

- **Reads the `/v2/` flag file** instead of `/v1/`. Releases before this one keep working on the `/v1/` file, but see a
  rolled-out flag as off for everyone.

Passes the Satee provider conformance suite v0.6.0.
