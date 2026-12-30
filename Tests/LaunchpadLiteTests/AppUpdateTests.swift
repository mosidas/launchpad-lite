import Testing

@testable import LaunchpadLite

@Test(arguments: [("1.4.0", true), ("0.0.0", false), (nil, false)])
func onlyReleasedVersionsUpdate(version: String?, expected: Bool) {
  #expect(canUpdate(version: version) == expected)
}
