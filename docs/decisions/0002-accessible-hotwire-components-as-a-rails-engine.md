# Accessible Hotwire Components as a Rails Engine

Status: accepted (generated, pending human review)

## Context

Teams building Rails applications with Hotwire often reinvent common UI patterns like dialogs and tabs, frequently missing accessibility features. This gem aims to provide reusable, accessible components with minimal JavaScript.

## Decision

Implement the components as view helpers in a Rails engine, with Turbo Frames for the inline edit and the pages of the
list, and Stimulus controllers for the dialog, the tabs, the toasts and the message of a loaded page.

## Consequences

Applications get the helpers without configuration. The gem depends on Rails and turbo-rails. The application must pin
or bundle the JavaScript controllers and register them, and it writes its own CSS.
