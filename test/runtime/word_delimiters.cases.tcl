runtime_case {string.txt::Literal closing brackets inside quoted words} runtime-asserted {
    set received {}
    proc helper args {set ::received $args}
    proc other {} {return preserved}
    eval $source
    assert_equal $received [list {# notice!!! #}]
    assert_equal [sentinel] preserved
    assert_equal "a]b [list x]" "a\]b x"
} "a\]b\nif \{ \[some text\] \} \{\n"

runtime_case {commands.txt::Literal exclamation marks in command arguments} runtime-asserted {
    proc helper args {return $args}
    assert_equal [eval $source] {!enabled foo!bar !}
}

runtime_case {commands.txt::Braced command names are literal words} runtime-asserted {
    set calls {}
    proc \" {value} {lappend ::calls [list quoted $value]}
    proc helper\ arg {} {lappend ::calls spaced}
    eval $source
    assert_equal $calls {{quoted body} spaced}
}

runtime_case {string.txt::Braced variable names followed by literal parentheses} runtime-asserted {
    set name ready
    foreach text {{ready now} ready} {
        assert_equal [eval $source] 1
    }
    set text readyX
    assert_equal [eval $source] 0
}

runtime_case {string.txt::Quote inside an unquoted word is literal} runtime-asserted {
    set a(i) base
    proc helper args {return $args}
    proc other {} {return preserved}
    eval $source
    assert_equal $n [list prefix "base+-+-\"" trailing]
    assert_equal [sentinel] preserved
}

runtime_case {string.txt::Colons and parentheses in words} runtime-asserted {
    set dir base
    set arr ARRAY
    set key KEY
    proc helper args {set ::words $args}
    eval $source
    assert_equal $path base:sub
    assert_equal $words [list (base:sub) ARRAY(KEY)]
    assert_equal [list [regexp (a|b) a] [regexp (a|b) b] [regexp (a|b) c]] {1 1 0}
}

runtime_case {regexp.txt::Regexp with a switch} runtime-asserted {
    set value AAb
    set matches {}
    proc record_match {command code result operation} {lappend ::matches $result}
    trace add execution regexp leave record_match
    eval $source
    trace remove execution regexp leave record_match
    assert_equal $matches {0 0 1}
    assert_equal [regexp -nocase ^a{2}b Ab] 0
    assert_equal [regexp -nocase ^a{2}b AAAb] 0
}

runtime_case {regexp.txt::Newline ends regexp before the next command} runtime-asserted {
    set calls 0
    proc other {} {incr ::calls; return next}
    assert_equal [eval $source] next
    assert_equal $calls 1
}

runtime_case {commands.txt::Literal midword delimiters do not protect word or command boundaries} \
    runtime-asserted {
    set calls {}
    proc helper args {lappend ::calls $args}
    eval $source
    assert_equal [llength $calls] 6
    assert_equal [lindex $calls 0] [list f(a b)]
    assert_equal [lindex $calls 1] [list f(]
    assert_equal [lindex $calls 2] [list tail)]
    assert_equal [lindex $calls 3] [list a\{ b\}]
    assert_equal [lindex $calls 4] [list c\{]
    assert_equal [lindex $calls 5] [list d\}]
    assert_equal [quantify] 1
} "foo(bar\nbaz)\nnext\}\n"

runtime_case {array.txt::Literal delimiters after substitutions in array indices} runtime-asserted {
    set key id
    set {items("id;tail")} quoted
    set {items(id;tail)} plain
    set "items(id\{tail)" brace
    set {items(id(extra)} paren
    set {items("$")} dollar
    eval $source
} "quoted\nplain\nbrace\nparen)\ndollar\n"
