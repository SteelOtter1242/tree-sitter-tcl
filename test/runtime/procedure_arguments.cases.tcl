runtime_case {procedures.txt::Quoted procedure arguments and a following procedure} \
    runtime-asserted {
    proc helper {} {uplevel 1 {list $x $y}}
    proc other {} {return preserved}
    eval $source
    assert_equal [info args f] {x y}
    assert_equal [f first {two words}] [list first {two words}]
    assert_equal [info args g] ""
    assert_equal [g] preserved
    proc helper {} {uplevel 1 {set args}}
    assert_equal [h first {two words}] [list first {two words}]
}

runtime_case {procedures.txt::Dynamic procedure arguments} runtime-asserted {
    set args {x y}
    proc helper {} {uplevel 1 {list $x $y}}
    proc other {} {uplevel 1 {list $x $y}}
    eval $source
    foreach name {f g} {
        assert_equal [info args $name] {x y}
        assert_equal [$name first {two words}] [list first {two words}]
    }
}
