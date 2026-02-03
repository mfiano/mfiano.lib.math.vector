(asdf:defsystem #:mfiano.lib.math.vector
  :description "A fast 2D/3D vector math library"
  :author "Michael Fiano <michael.fiano@gmail.com>"
  :license "MIT"
  :homepage "https://github.com/mfiano/mfiano.lib.math.vector"
  :encoding :utf-8
  :depends-on
  (#:mfiano.lib.base
   #:mfiano.lib.math.scalar)
  :in-order-to ((test-op (test-op #:mfiano.lib.math.vector/test)))
  :pathname "src"
  :serial t
  :components
  ((:file "vec2-f32")
   (:file "vec2-f64")
   (:file "vec3-f32")
   (:file "vec3-f64")))

(asdf:defsystem #:mfiano.lib.math.vector/test
  :description "Unit tests for mfiano.lib.math.vector"
  :author "Michael Fiano <michael.fiano@gmail.com>"
  :license "MIT"
  :homepage "https://github.com/mfiano/mfiano.lib.math.vector"
  :encoding :utf-8
  :depends-on
  (#:1am
   #:mfiano.lib.math.vector)
  :perform (test-op (o c) (symbol-call '#:1am '#:run))
  :pathname "test"
  :serial t
  :components
  ((:file "test")))
