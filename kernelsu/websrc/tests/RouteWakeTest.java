
package org.freebuds.research;

public final class RouteWakeTest {
  private static int checks;
  private static void check(boolean pass,String description) {
    if(!pass)throw new AssertionError(description);
    checks++;
  }
  public static void main(String[] args) {
    final String target="11:22:33:44:55:66";
    check(RouteWake.classify(1,8,target,target)==RouteWake.Route.MATCH,"exact selected A2DP");
    check(RouteWake.classify(1,8,"11:22:33:44:55:67",target)==RouteWake.Route.OTHER,"different selected A2DP");
    check(RouteWake.classify(1,2,null,target)==RouteWake.Route.OTHER,"confirmed non-A2DP route");
    check(RouteWake.classify(0,8,target,target)==RouteWake.Route.UNKNOWN,"empty query not an exit");
    check(RouteWake.classify(2,8,target,target)==RouteWake.Route.UNKNOWN,"multiple routes remain ambiguous");
    check(RouteWake.classify(1,8,null,target)==RouteWake.Route.UNKNOWN,"invalid address not accepted");
    check(RouteWake.classify(1,8,"00:00:00:00:00:00",target)==RouteWake.Route.UNKNOWN,"anonymous target not accepted");
    check(RouteWake.ready(RouteWake.Route.MATCH,false),"enter only on exact match");
    check(!RouteWake.ready(RouteWake.Route.MATCH,true),"manual pause retained on same route");
    check(RouteWake.ready(RouteWake.Route.OTHER,true),"manual pause clears on real departure");
    check(!RouteWake.ready(RouteWake.Route.UNKNOWN,true)&&!RouteWake.ready(RouteWake.Route.UNKNOWN,false),
        "unknown observations authorize nothing");

    RouteWake.Signals gate=new RouteWake.Signals();
    gate.change(); // Callback during listener registration.
    check(gate.reserve(20),"first route query immediately after callback registration");
    check(!gate.reserve(21),"already-observed callback does not spin");
    gate.change(); // Callback during initial Binder query; next probe must survive it.
    check(!gate.reserve(269)&&gate.delay(269)==1,"callback during query survives and obeys event coalescing");
    check(gate.reserve(270),"pending callback not lost before wait");
    for(int i=0;i<100;i++)gate.change();
    check(!gate.reserve(490),"callback burst coalesced");
    check(gate.reserve(520)&&!gate.reserve(521),"one read for callback storm");
    check(!gate.reserve(8519)&&gate.reserve(8520),"Binder route fallback wakes without inventory change at eight seconds");
    check(!gate.reserve(8521),"no continuously ready/polling loop");
    System.out.println("RouteWakeTest: "+checks+" checks passed");
  }
}

