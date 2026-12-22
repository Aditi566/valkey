# Validation-only harness for issues #5930 and #5931.
# Run the original tests with a fixed 7-second restart delay in the reported
# restart test. The original fixtures and assertions remain unchanged.
set fd [open tests/unit/cluster/cluster-migrateslots.tcl r]
set original [read $fd]
close $fd
set start [string first {test "Restart after RESP BGREWRITEAOF does not claim unassigned importing slot"} $original]
set end [string first {test "AOF maintains consistency through many migrations"} $original $start]
if {$start < 0 || $end <= $start} {error "Unable to locate reported tests"}
set block [string range $original $start [expr {$end - 1}]]
set needle {do_node_restart 0}
set pos [string first $needle $block]
if {$pos < 0 || [string first $needle $block [expr {$pos + 1}]] >= 0} {error "Unexpected restart call"}
set block [string map [list $needle {do_node_restart 0 7000
        puts "REPRO after 7000ms restart: R0=[lindex [R 0 ROLE] 0] R3=[lindex [R 3 ROLE] 0]"}] $block]
set original [string replace $original $start [expr {$end - 1}] $block]
set original [string map [list {proc do_node_restart {idx}} {proc do_node_restart {idx {delay 0}}} {R $idx DEBUG RESTART 0} {R $idx DEBUG RESTART $delay}] $original]
puts "REPRO: original tests, controlled restart delay 7000ms"
eval $original
