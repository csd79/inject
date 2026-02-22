(defsystem "inject"
  :description "Stick pieces of text into MS Word documents."
  :author      "Denes Cselovszki <denes.cselovszky@gmail.com>"
  :version     "0.03"
  :depends-on  ("ccom4" "ccoffice" "wax")
  :serial      t
  :components  ((:file "package")
                (:file "inject")))
