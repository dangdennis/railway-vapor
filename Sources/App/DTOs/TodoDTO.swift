import Vapor

struct TodoDTO: Content, Equatable {
    var id: UUID?
    var title: String

    func toModel() -> Todo {
        Todo(id: id, title: title)
    }
}
