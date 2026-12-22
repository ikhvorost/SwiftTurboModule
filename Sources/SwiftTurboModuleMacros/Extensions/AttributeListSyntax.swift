import SwiftSyntax

extension AttributeListSyntax {
  func attribute(named name: String) -> AttributeSyntax? {
    for case .attribute(let attr) in self where attr.attributeName.trimmedDescription == name {
      return attr
    }
    return nil
  }
}
