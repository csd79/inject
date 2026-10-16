;;;; -*- Mode: Common-Lisp; Author: denes.cselovszky@gmail.com -*- 
                                                                              ;

(in-package #:cl-user)


(defpackage #:inject
  (:use #:cl #:utils #:ccom4 #:ccoffice #:wax)
  (:export
   #:set-formfield
   #:set-checkbox
   #:set-bookmark
   #:list-formfields
   #:list-bookmarks
   #:act-on-description
   #:process-table
   #:load-descriptions
   #:injection
   
   #:clean-string ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
   ))
