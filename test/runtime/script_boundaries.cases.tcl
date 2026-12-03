runtime_case {commands.txt::Leading terminators in braced blocks and multi-command substitutions} \
    runtime-asserted {
    set v 3
    set calls {}
    set order {}
    proc helper args {lappend ::calls $args; return $args}
    proc setup {} {lappend ::order setup; return discarded}
    proc compute {value} {lappend ::order compute; expr {$value * 2}}
    eval $source
    assert_equal $order {setup compute}
    assert_equal $out 6
    assert_equal [llength $calls] 2
    assert_equal [lindex $calls 0] ""
    assert_equal [lindex $calls 1] {alpha beta}
    assert_equal $cont {alpha beta}
    assert_equal $words {first second}
    assert_equal $empty ""
    assert_equal [info args sentinel] ""
    assert_equal [sentinel] ""
}

runtime_case {array.txt::Newlines inside an array index} runtime-asserted {
    set key "\nkey\n"
    set items($key) stored
    set key "{a\nb}"
    set items($key) nested
    eval $source
} "stored\nnested\n"

runtime_case {procedures.txt::Newline inside a braced procedure argument default} runtime-asserted {
    eval $source
    assert_equal [info args p] a
    assert_equal [info default p a value] 1
    assert_equal $value 1
    assert_equal [info args q] b
    assert_equal [info default q b value] 1
    assert_equal $value 2
    assert_equal [p] ""
    assert_equal [q] ""
}

runtime_case {conditionals.txt::Backslash-newline in a braced expression} runtime-asserted {
    assert_equal [eval $source] ""
    assert_equal [expr [lindex $source 1]] 3
}

runtime_case {conditionals.txt::Multiline math function in braced expression} runtime-asserted {
    assert_equal [eval $source] ""
    assert_equal [expr [lindex $source 1]] [expr {sin(1)}]
}

runtime_case {conditionals.txt::Multiline braced condition with indented blank lines} \
    runtime-asserted {
    proc helper {} {incr ::calls}
    set results {}
    foreach v {0 5 20} {
        set calls 0
        eval $source
        lappend results $calls
    }
    assert_equal $results {0 1 1}
}

runtime_case {conditionals.txt::Newline before conditional body} expected-error {
    set v 1
    assert_error $source {TCL WRONGARGS} {wrong # args: no script following "1" argument}
}

runtime_case {conditionals.txt::Unbraced expression cannot cross a command newline} expected-error {
    assert_error $source {TCL PARSE EXPR UNBALANCED} {unbalanced open paren
in expression "sin("}
}
