// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RRuleSwift",
    products: [
        // Defines the library that your script can import
        .library(name: "RRuleSwift", targets: ["RRuleSwift"])
    ],
    dependencies: [],
    targets: [
        // The core RRuleSwift library target
        .target(
            name: "RRuleSwift",
            dependencies: [],
            path: "Sources",
            resources: [
                .copy("lib/rrule.js") // Adjust path if it's located directly in Sources/rrule.js
            ]
        ),
        .executableTarget(
            name: "myscript",
            dependencies: ["RRuleSwift"],
            path: "Scripts"
        ),
        .testTarget(
            name: "RRuleSwiftTests",
            dependencies: ["RRuleSwift"],
            path: "Tests/RRuleSwiftTests"
        )
    ]
)
