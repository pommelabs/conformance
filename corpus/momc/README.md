# momc corpus

Core Data models in the Xcode 3 format (`<Name>.xcdatamodel/` bundles holding
binary-plist `elements` and `layout` files), to pin down what `momc` produces.
They are copied unchanged from Erica Sadun's *iPhone Developer's Cookbook,
3.0 Edition* sample code (BSD licence), github.com/erica/iphone-3.0-cookbook-
at b8ca8905d17015839a0917e1dcd407d055890236:

- `Intro.xcdatamodel` (`C19-CoreData/00-Intro/newmodel.xcdatamodel`):
  `Department` and `Person` entities with string and date attributes, a
  to-many relationship with its inverse, and a to-one relationship without
  one (momc warns: "Department.manager should have an inverse").
- `Crayons.xcdatamodel` (`C19-CoreData/01-Section Color List/crayons.xcdatamodel`):
  one `Crayon` entity with three string attributes.
- `ToDoItems.xcdatamodel` (`C19-CoreData/03-Editable List/ToDoItems.xcdatamodel`):
  one `ToDoItem` entity with two string attributes.

`reference/xcode-<version>/` holds Xcode's compiled output for each
(`<Name>.mom`, a binary-plist `NSKeyedArchiver` archive) with an XML copy
(`<Name>.mom.xml`, from `plutil -convert xml1`) so it can be read without a
Mac. `momc-version.txt` names the momc build. They are made on a Mac with
`make-references.sh`, which runs:

    xcrun momc --sdkroot="$(xcrun --sdk iphoneos --show-sdk-path)" \
      --iphoneos-deployment-target 15.0 \
      <Name>.xcdatamodel reference/xcode-<version>/<Name>.mom
