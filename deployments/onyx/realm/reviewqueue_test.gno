package reviewqueue
import (
 "testing"
 "strings"
 "gno.land/p/nt/testutils/v0"
)
var chair = testutils.TestAddress("chair")
var author = testutils.TestAddress("author")
var alice = testutils.TestAddress("alice")
var bob = testutils.TestAddress("bob")

func reset() { spaces=nil; proposals=nil }
func mustPanic(t *testing.T, want string, f func()) {
 t.Helper()
 r:=revive(f)
 if r==nil { t.Fatalf("expected abort: %s",want) }
 if msg,ok:=r.(string); !ok || !strings.Contains(msg,want) { t.Fatalf("wrong abort: %v",r) }
}
func setup(cur realm) {
 reset(); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); CreateWorkspace(cross(cur),"Builders Club","Review community workshops")
 testing.SetOriginCaller(author); testing.SetRealm(testing.NewUserRealm(author)); Submit(cross(cur),1,"Host a workshop","A practical public workshop","Education")
}
func reviewing(cur realm) { setup(cur); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); AssignReviewers(cross(cur),1,alice,bob) }
func reviews(cur realm, a,b string) {
 reviewing(cur)
 testing.SetOriginCaller(alice); testing.SetRealm(testing.NewUserRealm(alice)); SubmitReview(cross(cur),1,a,"Clear assessment from reviewer one.")
 testing.SetOriginCaller(bob); testing.SetRealm(testing.NewUserRealm(bob)); SubmitReview(cross(cur),1,b,"Clear assessment from reviewer two.")
}
func TestCreateAndSubmit(cur realm,t *testing.T){ setup(cur); if spaces[0].Chair!=chair || proposals[0].Author!=author || proposals[0].Status!="submitted" { t.Fatal("incorrect initial state") } }
func TestApproval(cur realm,t *testing.T){ reviews(cur,"approve","approve"); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); Finalize(cross(cur),1); if proposals[0].Status!="approved" {t.Fatal("expected approval")} }
func TestRejection(cur realm,t *testing.T){ reviews(cur,"reject","reject"); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); Finalize(cross(cur),1); if proposals[0].Status!="rejected" {t.Fatal("expected rejection")} }
func TestMixedRequestsChanges(cur realm,t *testing.T){ reviews(cur,"approve","reject"); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); Finalize(cross(cur),1); if proposals[0].Status!="changes" {t.Fatal("expected changes")} }
func TestNonChairCannotAssign(cur realm,t *testing.T){ setup(cur); testing.SetOriginCaller(author); testing.SetRealm(testing.NewUserRealm(author)); mustPanic(t,"only workspace chair",func(){AssignReviewers(cross(cur),1,alice,bob)}) }
func TestNoSelfReview(cur realm,t *testing.T){ setup(cur); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); mustPanic(t,"distinct non-author",func(){AssignReviewers(cross(cur),1,author,bob)}) }
func TestNoDuplicateAssignees(cur realm,t *testing.T){ setup(cur); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); mustPanic(t,"distinct non-author",func(){AssignReviewers(cross(cur),1,alice,alice)}) }
func TestUnassignedCannotReview(cur realm,t *testing.T){ reviewing(cur); testing.SetOriginCaller(author); testing.SetRealm(testing.NewUserRealm(author)); mustPanic(t,"assigned reviewer",func(){SubmitReview(cross(cur),1,"approve","Looks good")}) }
func TestNoDuplicateReviews(cur realm,t *testing.T){ reviewing(cur); testing.SetOriginCaller(alice); testing.SetRealm(testing.NewUserRealm(alice)); SubmitReview(cross(cur),1,"approve","Looks good"); mustPanic(t,"one review per",func(){SubmitReview(cross(cur),1,"approve","Again")}) }
func TestNoEarlyFinalization(cur realm,t *testing.T){ reviewing(cur); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); mustPanic(t,"two reviews required",func(){Finalize(cross(cur),1)}) }
func TestChairOnlyFinalize(cur realm,t *testing.T){ reviews(cur,"approve","approve"); testing.SetOriginCaller(author); testing.SetRealm(testing.NewUserRealm(author)); mustPanic(t,"only workspace chair",func(){Finalize(cross(cur),1)}) }
func TestEmptyReasonRejected(cur realm,t *testing.T){ reviewing(cur); testing.SetOriginCaller(alice); testing.SetRealm(testing.NewUserRealm(alice)); mustPanic(t,"text is empty",func(){SubmitReview(cross(cur),1,"approve"," ")}) }
func TestInvalidVerdict(cur realm,t *testing.T){ reviewing(cur); testing.SetOriginCaller(alice); testing.SetRealm(testing.NewUserRealm(alice)); mustPanic(t,"invalid verdict",func(){SubmitReview(cross(cur),1,"maybe","Not sure")}) }
func TestRevisionKeepsHistory(cur realm,t *testing.T){ reviews(cur,"changes","approve"); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); Finalize(cross(cur),1); testing.SetOriginCaller(author); testing.SetRealm(testing.NewUserRealm(author)); Revise(cross(cur),1,"New budget and accessible venue"); if proposals[0].Round!=2 || len(proposals[0].Reviews)!=2 || len(proposals[0].History)!=6 || proposals[0].Status!="submitted" { t.Fatal("revision must preserve old records") } }
func TestOldReviewsCannotFinalizeNewRound(cur realm,t *testing.T){ reviews(cur,"changes","approve"); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); Finalize(cross(cur),1); testing.SetOriginCaller(author); testing.SetRealm(testing.NewUserRealm(author)); Revise(cross(cur),1,"New detail"); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); AssignReviewers(cross(cur),1,alice,bob); mustPanic(t,"two reviews required",func(){Finalize(cross(cur),1)}) }
func TestAuthorOnlyRevision(cur realm,t *testing.T){ reviews(cur,"changes","approve"); testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair)); Finalize(cross(cur),1); mustPanic(t,"only author",func(){Revise(cross(cur),1,"Override")}) }
func TestNoWithdrawDuringReview(cur realm,t *testing.T){ reviewing(cur); testing.SetOriginCaller(author); testing.SetRealm(testing.NewUserRealm(author)); mustPanic(t,"cannot withdraw",func(){Withdraw(cross(cur),1)}) }
func TestWithdraw(cur realm,t *testing.T){ setup(cur); testing.SetOriginCaller(author); testing.SetRealm(testing.NewUserRealm(author)); Withdraw(cross(cur),1); if proposals[0].Status!="withdrawn" { t.Fatal("withdraw failed") } }
func TestInvalidWorkspace(cur realm,t *testing.T){reset();testing.SetOriginCaller(author); testing.SetRealm(testing.NewUserRealm(author));mustPanic(t,"workspace not found",func(){Submit(cross(cur),1,"Title","Text","Other")})}
func TestNoEmptyTitle(cur realm,t *testing.T){setup(cur);testing.SetOriginCaller(author); testing.SetRealm(testing.NewUserRealm(author));mustPanic(t,"text is empty",func(){Submit(cross(cur),1," ","Text","Other")})}
func TestRenderEscapesInput(cur realm,t *testing.T){setup(cur);proposals[0].Title="<script>[bad](url)";if strings.Contains(Render(""),"<script>"){t.Fatal("unsafe render")}}
func TestNoReassignmentDuringReview(cur realm,t *testing.T){reviewing(cur);testing.SetOriginCaller(chair); testing.SetRealm(testing.NewUserRealm(chair));mustPanic(t,"not awaiting assignment",func(){AssignReviewers(cross(cur),1,alice,bob)})}
