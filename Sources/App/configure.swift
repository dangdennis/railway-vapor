import Fluent
import FluentPostgresDriver
import Leaf
import Vapor

public func configure(_ app: Application, database: SQLPostgresConfiguration? = nil) async throws {
    if let port = Environment.get("PORT").flatMap(Int.init) {
        app.http.server.configuration.port = port
    }

    let postgresConfig = database ?? SQLPostgresConfiguration(
        hostname: Environment.get("DATABASE_HOST") ?? "localhost",
        port: Environment.get("DATABASE_PORT").flatMap(Int.init(_:)) ?? SQLPostgresConfiguration.ianaPortNumber,
        username: Environment.get("DATABASE_USERNAME") ?? "vapor_username",
        password: Environment.get("DATABASE_PASSWORD") ?? "vapor_password",
        database: Environment.get("DATABASE_NAME") ?? "vapor_database",
        tls: .disable
    )
    app.databases.use(.postgres(configuration: postgresConfig), as: .psql)

    app.migrations.add(CreateTodo())

    app.views.use(.leaf)

    try await app.autoMigrate()

    try routes(app)
}
