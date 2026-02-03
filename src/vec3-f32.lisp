(in-package #:mfiano.lib.base.pkg)

(define-package #:mfiano.lib.math.vector.vector3.f32
  (:local-nicknames
   (#:s #:mfiano.lib.math.scalar.f32))
  (:shadow #:= #:+ #:- #:* #:/ #:lerp #:values #:vector)
  (:use #:mfiano.lib.base.util)
  ;; type
  (:export
   #:vector)
  ;; constructor
  (:export
   #:new)
  ;; constants
  (:export
   #:+zero+
   #:+ones+)
  ;; accessors
  (:export
   #:values
   #:with-values
   #:x
   #:y
   #:z)
  ;; operators
  (:export
   #:=
   #:+
   #:+!
   #:-
   #:-!
   #:*
   #:*!
   #:/
   #:/!
   #:copy
   #:copy!
   #:dot
   #:lerp
   #:lerp!
   #:magnitude
   #:magnitude^2
   #:normalize
   #:normalize!
   #:s*
   #:s*!
   #:zero
   #:zero!
   #:zero?))

(in-package #:mfiano.lib.math.vector.vector3.f32)

(deftype vector () '(f32-array 3))

;;; Operations

(define-constant +zero+ (make-f32-array 3) :test #'equalp)

(define-constant +ones+ (fill (make-f32-array 3) 1f0) :test #'equalp)

(define-ftype new (f32 f32 f32) vector)
(declaim (inline new))
(defun new (x y z)
  (declare (optimize (speed 3)))
  (let ((v (make-f32-array 3)))
    (setf (aref v 0) x (aref v 1) y (aref v 2) z)
    v))

(define-ftype x (vector) f32)
(declaim (inline x))
(defun x (v)
  (declare (optimize (speed 3)))
  (aref v 0))

(define-ftype (setf x) (f32 vector) f32)
(declaim (inline (setf x)))
(defun (setf x) (x v)
  (declare (optimize (speed 3)))
  (setf (aref v 0) x))

(define-ftype y (vector) f32)
(declaim (inline y))
(defun y (v)
  (declare (optimize (speed 3)))
  (aref v 1))

(define-ftype (setf y) (f32 vector) f32)
(declaim (inline (setf y)))
(defun (setf y) (y v)
  (declare (optimize (speed 3)))
  (setf (aref v 1) y))

(define-ftype z (vector) f32)
(declaim (inline z))
(defun z (v)
  (declare (optimize (speed 3)))
  (aref v 2))

(define-ftype (setf z) (f32 vector) f32)
(declaim (inline (setf z)))
(defun (setf z) (z v)
  (declare (optimize (speed 3)))
  (setf (aref v 2) z))

(define-ftype values (vector) (cl:values f32 f32 f32))
(declaim (inline values))
(defun values (v)
  (cl:values (aref v 0) (aref v 1) (aref v 2)))

(defmacro with-values (((prefix v) &rest rest) &body body)
  (once-only (v)
    `(symbol-macrolet
         ((,prefix ,v)
          (,(format-symbol (symbol-package prefix) "~@:(~{~a~}~)" (list prefix "X")) (aref ,v 0))
          (,(format-symbol (symbol-package prefix) "~@:(~{~a~}~)" (list prefix "Y")) (aref ,v 1))
          (,(format-symbol (symbol-package prefix) "~@:(~{~a~}~)" (list prefix "Z")) (aref ,v 2)))
       ,(if rest
            `(with-values ,rest ,@body)
            `(progn ,@body)))))

(define-ftype = (vector vector &key (:rel-tol f32) (:abs-tol f32)) boolean)
(declaim (inline =))
(defun = (v1 v2 &key (rel-tol 1f-6) (abs-tol 1f-6))
  (declare (optimize (speed 3)))
  (with-values ((v1 v1) (v2 v2))
    (and (s:= v1x v2x :rel-tol rel-tol :abs-tol abs-tol)
         (s:= v1y v2y :rel-tol rel-tol :abs-tol abs-tol)
         (s:= v1z v2z :rel-tol rel-tol :abs-tol abs-tol))))

(define-ftype zero! (vector) vector)
(declaim (inline zero!))
(defun zero! (out)
  (declare (optimize (speed 3)))
  (fill out 0f0)
  out)

(define-ftype zero () vector)
(declaim (inline zero))
(defun zero ()
  (declare (optimize (speed 3)))
  (new 0f0 0f0 0f0))

(define-ftype zero? (vector) boolean)
(declaim (inline zero?))
(defun zero? (v)
  (declare (optimize (speed 3)))
  (= v +zero+))

(define-ftype copy! (vector vector) vector)
(declaim (inline copy!))
(defun copy! (out v)
  (declare (optimize (speed 3)))
  (replace out v)
  out)

(define-ftype copy (vector) vector)
(declaim (inline copy))
(defun copy (v)
  (copy! (zero) v))

(define-ftype +! (vector vector vector) vector)
(declaim (inline +!))
(defun +! (out v1 v2)
  (declare (optimize (speed 3)))
  (with-values ((o out) (v1 v1) (v2 v2))
    (setf ox (cl:+ v1x v2x)
          oy (cl:+ v1y v2y)
          oz (cl:+ v1z v2z))
    out))

(define-ftype + (vector vector) vector)
(declaim (inline +))
(defun + (v1 v2)
  (declare (optimize (speed 3)))
  (+! (zero) v1 v2))

(define-ftype -! (vector vector vector) vector)
(declaim (inline -!))
(defun -! (out v1 v2)
  (declare (optimize (speed 3)))
  (with-values ((o out) (v1 v1) (v2 v2))
    (setf ox (cl:- v1x v2x)
          oy (cl:- v1y v2y)
          oz (cl:- v1z v2z))
    out))

(define-ftype - (vector vector) vector)
(declaim (inline -))
(defun - (v1 v2)
  (declare (optimize (speed 3)))
  (-! (zero) v1 v2))

(define-ftype *! (vector vector vector) vector)
(declaim (inline *!))
(defun *! (out v1 v2)
  (declare (optimize (speed 3)))
  (with-values ((o out) (v1 v1) (v2 v2))
    (setf ox (cl:* v1x v2x)
          oy (cl:* v1y v2y)
          oz (cl:* v1z v2z))
    out))

(define-ftype * (vector vector) vector)
(declaim (inline *))
(defun * (v1 v2)
  (declare (optimize (speed 3)))
  (*! (zero) v1 v2))

(define-ftype s*! (vector vector f32) vector)
(declaim (inline s*!))
(defun s*! (out v scalar)
  (declare (optimize (speed 3)))
  (with-values ((o out) (v v))
    (setf ox (cl:* vx scalar)
          oy (cl:* vy scalar)
          oz (cl:* vz scalar))
    out))

(define-ftype s* (vector f32) vector)
(declaim (inline s*))
(defun s* (v scalar)
  (declare (optimize (speed 3)))
  (s*! (zero) v scalar))

(define-ftype /! (vector vector vector) vector)
(declaim (inline /!))
(defun /! (out v1 v2)
  (declare (optimize (speed 3)))
  (with-values ((o out) (v1 v1) (v2 v2))
    (setf ox (if (zerop v2x) 0f0 (cl:/ v1x v2x))
          oy (if (zerop v2y) 0f0 (cl:/ v1y v2y))
          oz (if (zerop v2z) 0f0 (cl:/ v1z v2z)))
    out))

(define-ftype / (vector vector) vector)
(declaim (inline /))
(defun / (v1 v2)
  (declare (optimize (speed 3)))
  (/! (zero) v1 v2))

(define-ftype dot (vector vector) f32)
(declaim (inline dot))
(defun dot (v1 v2)
  (declare (optimize (speed 3)))
  (with-values ((v1 v1) (v2 v2))
    (cl:+ (cl:* v1x v2x) (cl:* v1y v2y) (cl:* v1z v2z))))

(define-ftype magnitude^2 (vector) f32)
(declaim (inline magnitude^2))
(defun magnitude^2 (v)
  (declare (optimize (speed 3)))
  (dot v v))

(define-ftype magnitude (vector) f32)
(declaim (inline magnitude))
(defun magnitude (v)
  (declare (optimize (speed 3)))
  (sqrt (dot v v)))

(define-ftype normalize! (vector vector) vector)
(declaim (inline normalize!))
(defun normalize! (out v)
  (declare (optimize (speed 3)))
  (with-values ((o out) (v v))
    (let ((magnitude (magnitude v)))
      (unless (zerop magnitude)
        (let ((inverse-magnitude (cl:/ magnitude)))
          (setf ox (cl:* vx inverse-magnitude)
                oy (cl:* vy inverse-magnitude)
                oz (cl:* vz inverse-magnitude)))))
    out))

(define-ftype normalize (vector) vector)
(declaim (inline normalize))
(defun normalize (v)
  (declare (optimize (speed 3)))
  (normalize! (zero) v))

(define-ftype lerp! (vector vector vector f32) vector)
(declaim (inline lerp!))
(defun lerp! (out v1 v2 factor)
  (declare (optimize (speed 3)))
  (with-values ((o out) (v1 v1) (v2 v2))
    (setf ox (s:lerp* v1x v2x factor)
          oy (s:lerp* v1y v2y factor)
          oz (s:lerp* v1z v2z factor))
    out))

(define-ftype lerp (vector vector f32) vector)
(declaim (inline lerp))
(defun lerp (v1 v2 factor)
  (declare (optimize (speed 3)))
  (lerp! (zero) v1 v2 factor))
