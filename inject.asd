(defsystem "inject"
  :description "Stick pieces of text into MS Word documents."
  :author      "Denes Cselovszki <denes.cselovszky@gmail.com>"
  :version     "0.05"
  :depends-on  ("utils" "ccom4" "ccoffice" "wax")
  :serial      t
  :components  ((:file "package")
                (:file "inject")))
