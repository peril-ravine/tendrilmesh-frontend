(function dartProgram(){function copyProperties(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
b[q]=a[q]}}function mixinPropertiesHard(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
if(!b.hasOwnProperty(q)){b[q]=a[q]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var s=function(){}
s.prototype={p:{}}
var r=new s()
if(!(Object.getPrototypeOf(r)&&Object.getPrototypeOf(r).p===s.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var q=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(q))return true}}catch(p){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var s=Object.create(b.prototype)
copyProperties(a.prototype,s)
a.prototype=s}}function inheritMany(a,b){for(var s=0;s<b.length;s++){inherit(b[s],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){var r=d()
if(a[b]!==s){A.y3(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.c(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.p9(b)
return new s(c,this)}:function(){if(s===null)s=A.p9(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.p9(a).prototype
return s}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var s=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var r=staticTearOffGetter(s)
a[b]=r}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var s=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var r=instanceTearOffGetter(c,s)
a[b]=r}function setOrUpdateInterceptorsByTag(a){var s=v.interceptorsByTag
if(!s){v.interceptorsByTag=a
return}copyProperties(a,s)}function setOrUpdateLeafTags(a){var s=v.leafTags
if(!s){v.leafTags=a
return}copyProperties(a,s)}function updateTypes(a){var s=v.types
var r=s.length
s.push.apply(s,a)
return r}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var s=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},r=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:s(0,0,null,["$0"],0),_instance_1u:s(0,1,null,["$1"],0),_instance_2u:s(0,2,null,["$2"],0),_instance_0i:s(1,0,null,["$0"],0),_instance_1i:s(1,1,null,["$1"],0),_instance_2i:s(1,2,null,["$2"],0),_static_0:r(0,null,["$0"],0),_static_1:r(1,null,["$1"],0),_static_2:r(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
pg(a,b,c,d){return{i:a,p:b,e:c,x:d}},
no(a){var s,r,q,p,o,n=a[v.dispatchPropertyName]
if(n==null)if($.pd==null){A.xr()
n=a[v.dispatchPropertyName]}if(n!=null){s=n.p
if(!1===s)return n.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return n.i
if(n.e===r)throw A.a(A.qp("Return interceptor for "+A.d(s(a,n))))}q=a.constructor
if(q==null)p=null
else{o=$.lP
if(o==null)o=$.lP=v.getIsolateTag("_$dart_js")
p=q[o]}if(p!=null)return p
p=A.xw(a)
if(p!=null)return p
if(typeof a=="function")return B.aI
s=Object.getPrototypeOf(a)
if(s==null)return B.a7
if(s===Object.prototype)return B.a7
if(typeof q=="function"){o=$.lP
if(o==null)o=$.lP=v.getIsolateTag("_$dart_js")
Object.defineProperty(q,o,{value:B.L,enumerable:false,writable:true,configurable:true})
return B.L}return B.L},
pX(a,b){if(a<0||a>4294967295)throw A.a(A.a5(a,0,4294967295,"length",null))
return J.uh(new Array(a),b)},
ug(a,b){if(a<0)throw A.a(A.aw("Length must be a non-negative integer: "+a,null))
return A.c(new Array(a),b.i("o<0>"))},
uh(a,b){var s=A.c(a,b.i("o<0>"))
s.$flags=1
return s},
pY(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
uj(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.pY(r))break;++b}return b},
uk(a,b){var s,r
for(;b>0;b=s){s=b-1
r=a.charCodeAt(s)
if(r!==32&&r!==13&&!J.pY(r))break}return b},
bM(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.cy.prototype
return J.du.prototype}if(typeof a=="string")return J.c2.prototype
if(a==null)return J.dt.prototype
if(typeof a=="boolean")return J.ft.prototype
if(Array.isArray(a))return J.o.prototype
if(typeof a!="object"){if(typeof a=="function")return J.af.prototype
if(typeof a=="symbol")return J.c4.prototype
if(typeof a=="bigint")return J.c3.prototype
return a}if(a instanceof A.m)return a
return J.no(a)},
at(a){if(typeof a=="string")return J.c2.prototype
if(a==null)return a
if(Array.isArray(a))return J.o.prototype
if(typeof a!="object"){if(typeof a=="function")return J.af.prototype
if(typeof a=="symbol")return J.c4.prototype
if(typeof a=="bigint")return J.c3.prototype
return a}if(a instanceof A.m)return a
return J.no(a)},
an(a){if(a==null)return a
if(Array.isArray(a))return J.o.prototype
if(typeof a!="object"){if(typeof a=="function")return J.af.prototype
if(typeof a=="symbol")return J.c4.prototype
if(typeof a=="bigint")return J.c3.prototype
return a}if(a instanceof A.m)return a
return J.no(a)},
xm(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.cy.prototype
return J.du.prototype}if(a==null)return a
if(!(a instanceof A.m))return J.bC.prototype
return a},
rz(a){if(typeof a=="number")return J.cz.prototype
if(a==null)return a
if(!(a instanceof A.m))return J.bC.prototype
return a},
nm(a){if(typeof a=="string")return J.c2.prototype
if(a==null)return a
if(!(a instanceof A.m))return J.bC.prototype
return a},
nn(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.af.prototype
if(typeof a=="symbol")return J.c4.prototype
if(typeof a=="bigint")return J.c3.prototype
return a}if(a instanceof A.m)return a
return J.no(a)},
k(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.bM(a).M(a,b)},
tu(a,b){if(typeof a=="number"&&typeof b=="number")return a>b
return J.rz(a).aJ(a,b)},
a2(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.rC(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.at(a).h(a,b)},
d9(a,b,c){if(typeof b==="number")if((Array.isArray(a)||A.rC(a,a[v.dispatchPropertyName]))&&!(a.$flags&2)&&b>>>0===b&&b<a.length)return a[b]=c
return J.an(a).l(a,b,c)},
pA(a){if(typeof a==="number")return Math.abs(a)
return J.xm(a).eA(a)},
eR(a,b){return J.an(a).v(a,b)},
tv(a,b){return J.nm(a).eD(a,b)},
pB(a){return J.nn(a).eE(a)},
tw(a,b,c){return J.nn(a).bO(a,b,c)},
os(a){return J.nn(a).eG(a)},
tx(a,b,c){return J.nn(a).bP(a,b,c)},
pC(a,b){return J.at(a).t(a,b)},
hP(a,b){return J.an(a).N(a,b)},
ty(a,b){return J.an(a).cZ(a,b)},
tz(a,b){return J.an(a).J(a,b)},
hQ(a){return J.an(a).gT(a)},
av(a){return J.bM(a).gB(a)},
ot(a){return J.at(a).gu(a)},
hR(a){return J.at(a).gF(a)},
ah(a){return J.an(a).gq(a)},
a9(a){return J.at(a).gk(a)},
pD(a){return J.bM(a).gK(a)},
tA(a,b){return J.nm(a).bY(a,b)},
ou(a,b,c){return J.an(a).ab(a,b,c)},
pE(a,b,c){return J.an(a).b1(a,b,c)},
tB(a,b){return J.an(a).a6(a,b)},
tC(a,b){return J.at(a).sk(a,b)},
tD(a,b,c,d,e){return J.an(a).U(a,b,c,d,e)},
hS(a,b){return J.an(a).a8(a,b)},
tE(a,b){return J.nm(a).R(a,b)},
tF(a,b){return J.an(a).fq(a,b)},
a3(a){return J.rz(a).bq(a)},
A(a){return J.bM(a).j(a)},
ov(a){return J.nm(a).a3(a)},
tG(a,b){return J.an(a).dh(a,b)},
G:function G(){},
ft:function ft(){},
dt:function dt(){},
dv:function dv(){},
bw:function bw(){},
fL:function fL(){},
bC:function bC(){},
af:function af(){},
c3:function c3(){},
c4:function c4(){},
o:function o(a){this.$ti=a},
fs:function fs(){},
jE:function jE(a){this.$ti=a},
cr:function cr(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
cz:function cz(){},
cy:function cy(){},
du:function du(){},
c2:function c2(){}},A={
r_(){var s=A.ru(1,1)
if(A.pR(s,"webgl2")!=null){if($.N().ga_()===B.o)return 1
return 2}if(A.pR(s,"webgl")!=null)return 1
return-1},
rs(){var s=v.G
return s.Intl.v8BreakIterator!=null&&s.Intl.Segmenter!=null},
uS(a){var s=null
if(!("RequiresClientICU" in a))return!1
return A.mw(A.ui(a,"RequiresClientICU",s,s,s,s))},
xl(a){var s,r="chromium/canvaskit.js"
switch(a.a){case 0:s=A.c([],t.s)
if(A.rs())s.push(r)
s.push("canvaskit.js")
break
case 1:s=A.c(["canvaskit.js"],t.s)
break
case 2:s=A.c([r],t.s)
break
case 3:s=A.c(["experimental_webparagraph/canvaskit.js"],t.s)
break
default:s=null}return s},
w4(){var s=A.xl(A.aL().geK())
return new A.aj(s,new A.mE(),A.aV(s).i("aj<1,b>"))},
x7(a,b){return b+a},
hK(){var s=0,r=A.t(t.m),q,p,o,n
var $async$hK=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:o=A
n=A
s=4
return A.j(A.mP(A.w4()),$async$hK)
case 4:s=3
return A.j(n.d6(b.default({locateFile:A.p3(A.wd())}),t.K),$async$hK)
case 3:p=o.aa(b)
if(A.uS(p.ParagraphBuilder)&&!A.rs())throw A.a(A.a8("The CanvasKit variant you are using only works on Chromium browsers. Please use a different CanvasKit variant, or use a Chromium browser."))
q=p
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$hK,r)},
mP(a){var s=0,r=A.t(t.m),q,p=2,o=[],n,m,l,k,j,i
var $async$mP=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:m=a.$ti,l=new A.b1(a,a.gk(0),m.i("b1<a4.E>")),m=m.i("a4.E")
case 3:if(!l.m()){s=4
break}k=l.d
n=k==null?m.a(k):k
p=6
s=9
return A.j(A.mO(n),$async$mP)
case 9:k=c
q=k
s=1
break
p=2
s=8
break
case 6:p=5
i=o.pop()
s=3
break
s=8
break
case 5:s=2
break
case 8:s=3
break
case 4:throw A.a(A.a8("Failed to download any of the following CanvasKit URLs: "+a.j(0)))
case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$mP,r)},
mO(a){var s=0,r=A.t(t.m),q,p,o
var $async$mO=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:p=v.G
o=p.window.document.baseURI
p=o==null?new p.URL(a):new p.URL(a,o)
s=3
return A.j(A.d6(import(A.xf(p.toString())),t.m),$async$mO)
case 3:q=c
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$mO,r)},
uN(a,b,c){var s=new v.G.window.flutterCanvasKit.Font(c),r=A.ki(A.c([0],t.t))
s.getGlyphBounds(r,null,null)
return new A.cc(b,a,c)},
tL(){var s=A.aL().b
s=s==null?null:s.canvasKitForceMultiSurfaceRasterizer
if((s==null?!1:s)||$.N().ga4()===B.p||$.N().ga4()===B.t)return new A.kd(new A.fJ(new A.ca(A.i(t.m,t.L)),new A.iu(),A.c([],t.cO)),A.i(t.R,t.dT))
return new A.kj(new A.fH(new A.c8(A.i(t.m,t.L)),new A.iv(),A.c([],t.bl)),A.i(t.R,t.g5))},
uC(a,b){var s,r=t.eH,q=A.c([],r)
r=A.c([],r)
s=A.ac(v.G.document,"flt-scene")
a.gZ().dq(s)
return new A.c9(new A.f7(q,r,t.bR),a,new A.fS(),new A.f4(),s)},
aL(){var s,r=$.qZ
if(r==null){r=v.G.window.flutterConfiguration
s=new A.jo()
if(r!=null)s.b=r
$.qZ=s
r=s}return r},
ki(a){$.N()
return a},
uA(a){var s=A.a0(a)
s.toString
return s},
di(a,b){var s=a.getComputedStyle(b)
return s},
tZ(a){return new A.iX(a)},
xu(){var s,r,q=$.mB
if(q!=null)return q
try{q=v.G
s=q.window.parent
if(s==null){$.mB=!1
return!1}q=s!==q.window
$.mB=q
return q}catch(r){$.mB=!0
return!0}},
u0(a){var s=a.languages
if(s==null)s=null
else{s=B.c.ab(s,new A.j_(),t.N)
s=A.aQ(s,s.$ti.i("a4.E"))}return s},
ac(a,b){var s=a.createElement(b)
return s},
ag(a){return A.aK($.x.eI(a,t.H,t.m))},
u1(a){var s
while(a.firstChild!=null){s=a.firstChild
s.toString
a.removeChild(s)}},
w(a,b,c){a.setProperty(b,c,"")},
pR(a,b){var s=a.getContext(b)
return s},
ru(a,b){var s
$.rw=$.rw+1
s=A.ac(v.G.window.document,"canvas")
if(b!=null)s.width=b
if(a!=null)s.height=a
return s},
xQ(a){return A.d6(v.G.window.fetch(a),t.X).ai(new A.nI(),t.m)},
hM(a){return A.xp(a)},
xp(a){var s=0,r=A.t(t._),q,p=2,o=[],n,m,l,k
var $async$hM=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:p=4
s=7
return A.j(A.xQ(a),$async$hM)
case 7:n=c
q=new A.fn(a,n)
s=1
break
p=2
s=6
break
case 4:p=3
k=o.pop()
m=A.Q(k)
throw A.a(new A.jv(a,m))
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$hM,r)},
u2(a){return A.d6(a.arrayBuffer(),t.X).ai(new A.j0(),t.A)},
va(a){return A.d6(a.read(),t.X).ai(new A.ly(),t.m)},
u_(a){return A.d6(a.load(),t.X).ai(new A.iY(),t.m)},
xd(a,b,c){var s,r,q=v.G
if(c==null)return new q.FontFace(a,A.ki(b))
else{q=q.FontFace
s=A.ki(b)
r=A.a0(c)
r.toString
return new q(a,s,r)}},
pS(a,b,c){a.addEventListener(b,c)
return new A.f9(b,a,c)},
rv(a){return new v.G.ResizeObserver(A.p3(new A.ng(a)))},
xf(a){if(v.G.window.trustedTypes!=null)return $.ts().createScriptURL(a)
return a},
hL(a){return A.xj(a)},
xj(a){var s=0,r=A.t(t.dY),q,p,o,n,m,l,k
var $async$hL=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:m={}
k=t._
s=3
return A.j(A.hM(a.cd("FontManifest.json")),$async$hL)
case 3:l=k.a(c)
if(!l.gd1()){$.aX().$1("Font manifest does not exist at `"+l.a+"` - ignoring.")
q=new A.dp(A.c([],t.gb))
s=1
break}p=B.M.fY(B.a_)
m.a=null
o=p.ak(new A.hr(new A.nj(m),[],t.cm))
s=4
return A.j(l.gfe().c4(new A.nk(o)),$async$hL)
case 4:o.D()
m=m.a
if(m==null)throw A.a(A.bP(u.g))
m=J.ou(t.j.a(m),new A.nl(),t.gd)
n=A.aQ(m,m.$ti.i("a4.E"))
q=new A.dp(n)
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$hL,r)},
ub(a,b){return new A.dm()},
nu(a){var s=0,r=A.t(t.H),q,p,o
var $async$nu=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:if($.eH!==B.W){s=1
break}$.eH=B.aA
p=A.aL()
if(a!=null)p.b=a
if(!B.a.E("ext.flutter.disassemble","ext."))A.ao(A.cq("ext.flutter.disassemble","method","Must begin with ext."))
if($.r2.h(0,"ext.flutter.disassemble")!=null)A.ao(A.aw("Extension already registered: ext.flutter.disassemble",null))
$.r2.l(0,"ext.flutter.disassemble",$.x.jw(new A.nv(),t.a9,t.N,t.ck))
p=A.aL().b
o=new A.i8(p==null?null:p.assetBase)
A.wM(o)
s=3
return A.j(A.oB(A.c([new A.nw().$0(),A.hH()],t.fG),t.H),$async$nu)
case 3:$.eH=B.X
case 1:return A.q(q,r)}})
return A.r($async$nu,r)},
pe(){var s=0,r=A.t(t.H),q,p,o,n,m
var $async$pe=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:if($.eH!==B.X){s=1
break}$.eH=B.aB
p=$.N().ga_()
if($.fP==null)$.fP=A.uM(p===B.q)
if($.oE==null)$.oE=A.ul()
p=v.G
if(p.document.querySelector("meta[name=generator][content=Flutter]")==null){o=A.ac(p.document,"meta")
o.name="generator"
o.content="Flutter"
p.document.head.append(o)}p=A.aL().b
p=p==null?null:p.multiViewEnabled
if(!(p==null?!1:p)){p=A.aL().b
p=p==null?null:p.hostElement
if($.nb==null){n=$.ab()
m=new A.cw(A.oA(null,t.H),0,n,A.pT(p),A.pQ(p))
m.dw(0,n,p,null)
$.nb=m
p=n.ga0()
n=$.nb
n.toString
p.kN(n)}$.nb.toString}$.eH=B.aC
case 1:return A.q(q,r)}})
return A.r($async$pe,r)},
wM(a){if(a===$.hG)return
$.hG=a},
hH(){var s=0,r=A.t(t.H),q,p,o
var $async$hH=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:p=$.eQ().ghZ()
p.I(0)
if($.qk==null)$.qk=B.au
q=$.hG
s=q!=null?2:3
break
case 2:q.toString
o=p
s=5
return A.j(A.hL(q),$async$hH)
case 5:s=4
return A.j(o.ah(b),$async$hH)
case 4:case 3:return A.q(null,r)}})
return A.r($async$hH,r)},
u9(a,b){return{addView:A.aK(a),removeView:A.aK(new A.jn(b))}},
ua(a,b){var s,r=A.aK(new A.jp(b)),q=new A.jq(a)
if(typeof q=="function")A.ao(A.aw("Attempting to rewrap a JS function.",null))
s=function(c,d){return function(){return c(d)}}(A.w1,q)
s[$.eP()]=q
return{initializeEngine:r,autoStart:s}},
u8(a){return{runApp:A.aK(new A.jm(a))}},
ow(a){return new v.G.Promise(A.p3(new A.iN(a)))},
p2(a){var s=B.d.bq(a)
return A.fb(B.d.bq((a-s)*1000),s)},
w0(a,b){var s={}
s.a=null
return new A.mD(s,a,b)},
ul(){var s=new A.fx(A.i(t.N,t.L))
s.h9()
return s},
un(a){var s
A:{if(B.o===a||B.q===a){s=new A.dC(A.pi("M,2\u201ew\u2211wa2\u03a9q\u2021qb2\u02dbx\u2248xc3 c\xd4j\u2206jd2\xfee\xb4ef2\xfeu\xa8ug2\xfe\xff\u02c6ih3 h\xce\xff\u2202di3 i\xc7c\xe7cj2\xd3h\u02d9hk2\u02c7\xff\u2020tl5 l@l\xfe\xff|l\u02dcnm1~mn3 n\u0131\xff\u222bbo2\xaer\u2030rp2\xacl\xd2lq2\xc6a\xe6ar3 r\u03c0p\u220fps3 s\xd8o\xf8ot2\xa5y\xc1yu3 u\xa9g\u02ddgv2\u02dak\uf8ffkw2\xc2z\xc5zx2\u0152q\u0153qy5 y\xcff\u0192f\u02c7z\u03a9zz5 z\xa5y\u2021y\u2039\xff\u203aw.2\u221av\u25cav;4\xb5m\xcds\xd3m\xdfs/2\xb8z\u03a9z"))
break A}if(B.F===a){s=new A.dC(A.pi(';b1{bc1&cf1[fg1]gm2<m?mn1}nq3/q@q\\qv1@vw3"w?w|wx2#x)xz2(z>y'))
break A}if(B.E===a||B.A===a||B.a6===a){s=new A.dC(A.pi("8a2@q\u03a9qk1&kq3@q\xc6a\xe6aw2<z\xabzx1>xy2\xa5\xff\u2190\xffz5<z\xbby\u0141w\u0142w\u203ay;2\xb5m\xbam"))
break A}s=null}return s},
um(a){var s
if(a.length===0)return 98784247808
s=B.br.h(0,a)
return s==null?B.a.gB(a)+98784247808:s},
u3(){var s,r=null,q=A.c([],t.dq),p=A.oy(),o=A.ry()
if($.pU)s=928
else s=896
p=new A.fg(new A.i6(q),new A.dM(new A.dj(s),!1,!1,B.P,o,p,"/",r,r,r,r,r),A.c([$.aO()],t.cd))
p.h6()
return p},
oy(){var s,r,q,p,o=v.G,n=o.window,m=A.u0(n.navigator)
if(m==null||m.length===0)return B.bf
s=A.c([],t.e)
for(n=m.length,r=0;r<m.length;m.length===n||(0,A.M)(m),++r){q=m[r]
p=new o.Intl.Locale(q)
s.push(new A.cC(p.language,p.script,p.region))}return s},
bs(a,b){if(a==null)return
b.c6(a)},
eM(a,b,c){if(a==null)return
if(b===$.x)a.$1(c)
else b.dc(a,c)},
ry(){var s,r=v.G.document.documentElement
r.toString
s=A.ph(r)
return(s==null?16:s)/16},
x9(a){var s
A:{if(0===a){s=1
break A}if(1===a){s=4
break A}if(2===a){s=2
break A}s=B.b.fS(1,a)
break A}return s},
q1(a,b,c,d){var s,r=A.ag(b)
if(c==null)d.addEventListener(a,r)
else{s=A.a0(A.ai(["passive",c],t.N,t.K))
s.toString
d.addEventListener(a,r,s)}return new A.fz(a,d,r)},
e1(a){var s=B.d.bq(a)
return A.fb(B.d.bq((a-s)*1000),s)},
rt(a,b,c){var s,r=b.gZ(),q=r.a,p=$.Z
if((p==null?$.Z=A.aY():p).b&&J.k(a.offsetX,0)&&J.k(a.offsetY,0))return A.w7(a,q)
if(c==null){p=a.target
p.toString
c=p}if(r.e.contains(c))$.pz().gfX()
if(c!==q){s=q.getBoundingClientRect()
return new A.cH(a.clientX-s.x,a.clientY-s.y)}return new A.cH(a.offsetX,a.offsetY)},
w7(a,b){var s,r,q=a.clientX,p=a.clientY
for(s=b;s.offsetParent!=null;s=r){q-=s.offsetLeft-s.scrollLeft
p-=s.offsetTop-s.scrollTop
r=s.offsetParent
r.toString}return new A.cH(q,p)},
uM(a){var s=new A.kt(A.i(t.N,t.p),a)
s.ha(a)
return s},
wE(a){},
hN(a){var s=v.G.parseFloat(a)
if(isNaN(s))return null
return s},
ph(a){var s,r
if("computedStyleMap" in a){s=a.computedStyleMap().get("font-size")
r=s==null?null:s.value}else r=null
return r==null?A.hN(A.di(v.G.window,a).getPropertyValue("font-size")):r},
pF(a){var s=a===B.N?"assertive":"polite",r=A.ac(v.G.document,"flt-announcement-"+s),q=r.style
A.w(q,"position","fixed")
A.w(q,"overflow","hidden")
A.w(q,"transform","translate(-99999px, -99999px)")
A.w(q,"width","1px")
A.w(q,"height","1px")
q=A.a0(s)
q.toString
r.setAttribute("aria-live",q)
return r},
aY(){var s,r,q=v.G,p=A.ac(q.document,"flt-announcement-host")
q.document.body.append(p)
s=A.pF(B.ai)
r=A.pF(B.N)
p.append(s)
p.append(r)
q=B.ac.t(0,$.N().ga_())?new A.iU():new A.ka()
return new A.jd(new A.hT(),new A.ji(),new A.kD(q),B.D,A.c([],t.eb))},
u4(a,b){var s=t.S,r=t.fF
r=new A.je(A.i(s,r),A.i(t.N,s),A.i(s,r),A.c([],t.o),A.c([],t.c))
r.h7(a,b)
return r},
uQ(a){var s,r=$.qd
if(r!=null)s=r.a===a
else s=!1
if(s)return r
return $.qd=new A.kE(a,A.i(t.N,t.i),A.c([],t.V),$,$,$,null,null)},
ud(a){return new A.fm(a,A.i(t.N,t.i),A.c([],t.V),$,$,$,null,null)},
b5(a,b,c){A.w(a.style,b,c)},
tV(a,b){var s=new A.iH(a,A.cN(!1,t.ev))
s.h5(a,b)
return s},
pQ(a){var s,r,q
if(a!=null){s=$.rQ().c
return A.tV(a,new A.P(s,A.n(s).i("P<1>")))}else{s=new A.fk(A.cN(!1,t.ev))
r=v.G
q=r.window.visualViewport
if(q==null)q=r.window
s.b=A.pS(q,"resize",A.ag(s.giH()))
return s}},
pT(a){var s,r,q,p="0",o="none"
if(a!=null){A.u1(a)
s=A.a0("custom-element")
s.toString
a.setAttribute("flt-embedding",s)
return new A.iK(a)}else{s=v.G.document.body
s.toString
r=new A.fl(s)
q=A.a0("full-page")
q.toString
s.setAttribute("flt-embedding",q)
r.hn()
A.b5(s,"position","fixed")
A.b5(s,"top",p)
A.b5(s,"right",p)
A.b5(s,"bottom",p)
A.b5(s,"left",p)
A.b5(s,"overflow","hidden")
A.b5(s,"padding",p)
A.b5(s,"margin",p)
A.b5(s,"user-select",o)
A.b5(s,"-webkit-user-select",o)
A.b5(s,"touch-action",o)
return r}},
qh(a,b,c,d){var s=A.ac(v.G.document,"style")
if(d!=null)s.nonce=d
s.id=c
b.appendChild(s)
A.x0(s,a,"normal normal 14px sans-serif")},
x0(a,b,c){var s,r,q,p=v.G
a.append(p.document.createTextNode(b+" flt-scene-host {  font: "+c+";}"+b+" flt-semantics input[type=range] {  appearance: none;  -webkit-appearance: none;  width: 100%;  position: absolute;  border: none;  top: 0;  right: 0;  bottom: 0;  left: 0;}"+b+" input::selection {  background-color: transparent;}"+b+" textarea::selection {  background-color: transparent;}"+b+" flt-semantics input,"+b+" flt-semantics textarea,"+b+' flt-semantics [contentEditable="true"] {  caret-color: transparent;}'+b+" .flt-text-editing::placeholder {  opacity: 0;}"+b+":focus { outline: rgb(0, 0, 0) none 0px;}"))
if($.N().ga4()===B.p)a.append(p.document.createTextNode(b+" * {  -webkit-tap-highlight-color: transparent;}"+b+" flt-semantics input[type=range]::-webkit-slider-thumb {  -webkit-appearance: none;}"))
if($.N().ga4()===B.t)a.append(p.document.createTextNode(b+" flt-paragraph,"+b+" flt-span {  line-height: 100%;}"))
if($.N().ga4()===B.w||$.N().ga4()===B.p)a.append(p.document.createTextNode(b+" .transparentTextEditing:-webkit-autofill,"+b+" .transparentTextEditing:-webkit-autofill:hover,"+b+" .transparentTextEditing:-webkit-autofill:focus,"+b+" .transparentTextEditing:-webkit-autofill:active {  opacity: 0 !important;}"))
r=$.N().gcM()
if(B.a.t(r,"Edg/"))try{a.append(p.document.createTextNode(b+" input::-ms-reveal {  display: none;}"))}catch(q){s=A.Q(q)
if(s!=null&&t.c0.b(s)&&A.c1(s,"DOMException"))p.window.console.warn(J.A(s))
else throw q}},
eS:function eS(a){var _=this
_.a=a
_.d=_.c=_.b=null},
i_:function i_(a,b){this.a=a
this.b=b},
i3:function i3(a){this.a=a},
i4:function i4(a){this.a=a},
i0:function i0(a){this.a=a},
i1:function i1(a){this.a=a},
i2:function i2(a){this.a=a},
i6:function i6(a){this.a=a},
mE:function mE(){},
kH:function kH(a,b,c,d,e){var _=this
_.a=a
_.c=b
_.d=c
_.e=d
_.f=e
_.w=_.r=null},
kI:function kI(){},
kJ:function kJ(){},
kK:function kK(){},
cc:function cc(a,b,c){this.a=a
this.b=b
this.c=c},
dW:function dW(a,b,c){this.a=a
this.b=b
this.c=c},
c_:function c_(a,b,c){this.a=a
this.b=b
this.c=c},
iD:function iD(){},
it:function it(a,b){var _=this
_.e=null
_.f=$
_.r=a
_.a=$
_.d=b},
iu:function iu(){},
iv:function iv(){},
iw:function iw(a){this.a=a},
f_:function f_(){},
cs:function cs(a,b){var _=this
_.a=a
_.d=_.c=null
_.e=!1
_.f=-1
_.r=$
_.w=b
_.y=null},
ct:function ct(a,b,c){var _=this
_.Q=a
_.a=b
_.d=_.c=null
_.e=!1
_.f=-1
_.r=$
_.w=c
_.y=null},
dd:function dd(){},
ix:function ix(a,b,c){this.a=a
this.b=b
this.c=c},
c8:function c8(a){this.a=a},
ca:function ca(a){this.a=a},
f3:function f3(a){this.a=a},
f7:function f7(a,b,c){this.c=a
this.d=b
this.$ti=c},
kd:function kd(a,b){this.a=a
this.b=b},
ke:function ke(a,b){this.a=a
this.b=b},
c7:function c7(a,b,c,d){var _=this
_.a=a
_.b=b
_.d=c
_.e=$
_.f=d},
kj:function kj(a,b){this.a=a
this.c=b},
kk:function kk(a,b){this.a=a
this.b=b},
c9:function c9(a,b,c,d,e){var _=this
_.x=a
_.a=b
_.b=c
_.d=d
_.e=$
_.f=e},
ks:function ks(){},
cQ:function cQ(){},
fS:function fS(){},
dV:function dV(){},
fH:function fH(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
fJ:function fJ(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
kO:function kO(){},
bQ:function bQ(a,b){this.a=a
this.b=b},
jo:function jo(){this.b=null},
ff:function ff(){},
iX:function iX(a){this.a=a},
j_:function j_(){},
nI:function nI(){},
fn:function fn(a,b){this.a=a
this.b=b},
jx:function jx(a){this.a=a},
jw:function jw(a,b){this.a=a
this.b=b},
jv:function jv(a,b){this.a=a
this.b=b},
j0:function j0(){},
ly:function ly(){},
iY:function iY(){},
f9:function f9(a,b,c){this.a=a
this.b=b
this.c=c},
dh:function dh(a,b){this.a=a
this.b=b},
ng:function ng(a){this.a=a},
na:function na(){},
cf:function cf(a,b){this.a=a
this.b=-1
this.$ti=b},
e9:function e9(a,b){this.a=a
this.$ti=b},
cx:function cx(a,b){this.a=a
this.b=b},
c0:function c0(a,b){this.a=a
this.b=b},
dp:function dp(a){this.a=a},
nj:function nj(a){this.a=a},
nk:function nk(a){this.a=a},
nl:function nl(){},
ni:function ni(){},
ap:function ap(){},
fj:function fj(){},
dm:function dm(){},
dn:function dn(){},
da:function da(){},
bX:function bX(a,b){this.a=a
this.b=b},
nv:function nv(){},
nw:function nw(){},
jn:function jn(a){this.a=a},
jp:function jp(a){this.a=a},
jq:function jq(a){this.a=a},
jm:function jm(a){this.a=a},
iN:function iN(a){this.a=a},
iL:function iL(a){this.a=a},
iM:function iM(a){this.a=a},
mZ:function mZ(){},
n_:function n_(){},
n0:function n0(){},
n1:function n1(){},
n2:function n2(){},
n3:function n3(){},
n4:function n4(){},
n5:function n5(){},
mD:function mD(a,b,c){this.a=a
this.b=b
this.c=c},
fx:function fx(a){this.a=$
this.b=a},
jL:function jL(a){this.a=a},
jM:function jM(a){this.a=a},
jN:function jN(a){this.a=a},
jO:function jO(a){this.a=a},
aZ:function aZ(a){this.a=a},
jP:function jP(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.f=d
_.r=e},
jV:function jV(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jW:function jW(a){this.a=a},
jX:function jX(a,b,c){this.a=a
this.b=b
this.c=c},
jY:function jY(a,b){this.a=a
this.b=b},
jR:function jR(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
jS:function jS(a,b,c){this.a=a
this.b=b
this.c=c},
jT:function jT(a,b){this.a=a
this.b=b},
jU:function jU(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jQ:function jQ(a,b,c){this.a=a
this.b=b
this.c=c},
jZ:function jZ(a,b){this.a=a
this.b=b},
f4:function f4(){},
fg:function fg(a,b,c){var _=this
_.a=$
_.b=a
_.c=b
_.f=c
_.z=_.w=_.r=$
_.ok=_.k4=_.k1=null},
jc:function jc(a){this.a=a},
j8:function j8(a){this.a=a},
ja:function ja(a,b){this.a=a
this.b=b},
jb:function jb(){},
j9:function j9(a){this.a=a},
dM:function dM(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l},
kf:function kf(a){this.a=a},
i5:function i5(){},
h8:function h8(a,b,c,d){var _=this
_.c=a
_.d=b
_.r=_.f=_.e=$
_.a=c
_.b=d},
lq:function lq(a){this.a=a},
lp:function lp(a){this.a=a},
lr:function lr(a){this.a=a},
fA:function fA(a){this.a=a},
k6:function k6(a){this.a=a},
k7:function k7(a,b){this.a=a
this.b=b},
cj:function cj(a,b){this.a=a
this.b=b},
h0:function h0(a,b,c){var _=this
_.a=a
_.b=b
_.c=null
_.d=c
_.e=null
_.x=_.w=_.r=_.f=$},
la:function la(a){this.a=a},
lb:function lb(a){this.a=a},
lc:function lc(a){this.a=a},
ld:function ld(a){this.a=a},
fM:function fM(a,b,c,d,e,f,g){var _=this
_.c=a
_.d=b
_.e=c
_.f=d
_.r=e
_.w=f
_.x=g
_.y=null},
fc:function fc(a,b){this.a=a
this.b=b},
ky:function ky(){this.a=null},
kz:function kz(){},
kn:function kn(a,b,c){var _=this
_.a=null
_.b=a
_.d=b
_.e=c
_.f=$},
f0:function f0(){this.a=null
this.c=!1},
kp:function kp(){},
fz:function fz(a,b,c){this.a=a
this.b=b
this.c=c},
ln:function ln(){},
lo:function lo(a){this.a=a},
ms:function ms(){},
mt:function mt(a){this.a=a},
b3:function b3(a,b){this.a=a
this.b=b},
cS:function cS(){this.a=0},
lX:function lX(a,b,c){var _=this
_.r=a
_.a=b
_.b=c
_.c=null
_.f=_.e=_.d=!1},
lZ:function lZ(){},
lY:function lY(a,b,c){this.a=a
this.b=b
this.c=c},
m0:function m0(a){this.a=a},
m_:function m_(a){this.a=a},
m1:function m1(a){this.a=a},
m2:function m2(a){this.a=a},
m3:function m3(a){this.a=a},
m4:function m4(a){this.a=a},
m5:function m5(a){this.a=a},
cV:function cV(a,b){this.a=null
this.b=a
this.c=b},
lL:function lL(a){this.a=a
this.b=0},
lM:function lM(a,b){this.a=a
this.b=b},
ko:function ko(){},
oN:function oN(){},
kt:function kt(a,b){this.a=a
this.b=0
this.c=b},
ku:function ku(a){this.a=a},
kv:function kv(a,b,c){this.a=a
this.b=b
this.c=c},
kw:function kw(a){this.a=a},
dP:function dP(){},
eU:function eU(a,b){this.a=a
this.b=b},
hT:function hT(){},
dj:function dj(a){this.a=a},
ds:function ds(a,b){this.a=a
this.b=b},
jd:function jd(a,b,c,d,e){var _=this
_.a=a
_.b=!1
_.c=b
_.d=c
_.f=d
_.r=null
_.w=e},
ji:function ji(){},
jh:function jh(a){this.a=a},
je:function je(a,b,c,d,e){var _=this
_.c=null
_.e=a
_.f=b
_.r=c
_.w=d
_.x=e},
jg:function jg(a){this.a=a},
jf:function jf(a,b){this.a=a
this.b=b},
kD:function kD(a){this.a=a},
kC:function kC(){},
iU:function iU(){this.b=null
this.a=$},
iV:function iV(a){this.a=a},
ka:function ka(){var _=this
_.c=_.b=null
_.d=0
_.e=!1
_.a=$},
kc:function kc(a){this.a=a},
kb:function kb(a){this.a=a},
kE:function kE(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
k9:function k9(a,b){this.a=a
this.b=b},
km:function km(a,b,c){this.a=a
this.b=b
this.c=c},
jC:function jC(){},
jD:function jD(){},
iG:function iG(){},
fm:function fm(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
kx:function kx(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
iR:function iR(){},
jy:function jy(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
hU:function hU(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
jj:function jj(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
kV:function kV(){},
kW:function kW(){},
fo:function fo(){this.f=this.a=$},
eV:function eV(a,b){this.a=a
this.b=b},
iH:function iH(a,b){var _=this
_.b=a
_.d=_.c=$
_.e=b},
iI:function iI(a){this.a=a},
iJ:function iJ(a){this.a=a},
f6:function f6(){},
fk:function fk(a){this.b=$
this.c=a},
f8:function f8(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=$},
iZ:function iZ(a,b,c,d){var _=this
_.a=a
_.d=b
_.e=c
_.f=d
_.r=null},
iK:function iK(a){this.a=a
this.b=$},
fl:function fl(a){this.a=a},
fi:function fi(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
ju:function ju(a,b){this.a=a
this.b=b},
mW:function mW(){},
le:function le(){},
lf:function lf(a,b,c){this.a=a
this.b=b
this.c=c},
bu:function bu(){},
hc:function hc(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=$
_.f=!1
_.as=_.z=_.y=_.r=$
_.at=null
_.ch=d},
cw:function cw(a,b,c,d,e){var _=this
_.CW=null
_.cx=a
_.a=b
_.b=c
_.c=d
_.d=$
_.f=!1
_.as=_.z=_.y=_.r=$
_.at=null
_.ch=e},
h2:function h2(){},
ha:function ha(){},
hC:function hC(){},
oC:function oC(){},
pb(){return $},
iy(a,b,c){if(t.Q.b(a))return new A.ea(a,b.i("@<0>").G(c).i("ea<1,2>"))
return new A.bR(a,b.i("@<0>").G(c).i("bR<1,2>"))},
q0(a){return new A.bv("Field '"+a+"' has been assigned during initialization.")},
oF(a){return new A.bv("Field '"+a+"' has not been initialized.")},
uo(a){return new A.bv("Field '"+a+"' has already been initialized.")},
nq(a){var s,r=a^48
if(r<=9)return r
s=a|32
if(97<=s&&s<=102)return s-87
return-1},
bl(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
kP(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
eL(a,b,c){return a},
pf(a){var s,r
for(s=$.cn.length,r=0;r<s;++r)if(a===$.cn[r])return!0
return!1},
dU(a,b,c,d){A.aF(b,"start")
if(c!=null){A.aF(c,"end")
if(b>c)A.ao(A.a5(b,0,c,"start",null))}return new A.dT(a,b,c,d.i("dT<0>"))},
k5(a,b,c,d){if(t.Q.b(a))return new A.bY(a,b,c.i("@<0>").G(d).i("bY<1,2>"))
return new A.bb(a,b,c.i("@<0>").G(d).i("bb<1,2>"))},
qe(a,b,c){var s="count"
if(t.Q.b(a)){A.i7(b,s)
A.aF(b,s)
return new A.cv(a,b,c.i("cv<0>"))}A.i7(b,s)
A.aF(b,s)
return new A.bj(a,b,c.i("bj<0>"))},
b0(){return new A.bk("No element")},
pW(){return new A.bk("Too few elements")},
bE:function bE(){},
eY:function eY(a,b){this.a=a
this.$ti=b},
bR:function bR(a,b){this.a=a
this.$ti=b},
ea:function ea(a,b){this.a=a
this.$ti=b},
e3:function e3(){},
lu:function lu(a,b){this.a=a
this.b=b},
bS:function bS(a,b){this.a=a
this.$ti=b},
bT:function bT(a,b){this.a=a
this.$ti=b},
iA:function iA(a,b){this.a=a
this.b=b},
iz:function iz(a){this.a=a},
bv:function bv(a){this.a=a},
bV:function bV(a){this.a=a},
nE:function nE(){},
kF:function kF(){},
l:function l(){},
a4:function a4(){},
dT:function dT(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
b1:function b1(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bb:function bb(a,b,c){this.a=a
this.b=b
this.$ti=c},
bY:function bY(a,b,c){this.a=a
this.b=b
this.$ti=c},
cD:function cD(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
aj:function aj(a,b,c){this.a=a
this.b=b
this.$ti=c},
aU:function aU(a,b,c){this.a=a
this.b=b
this.$ti=c},
h4:function h4(a,b){this.a=a
this.b=b},
bj:function bj(a,b,c){this.a=a
this.b=b
this.$ti=c},
cv:function cv(a,b,c){this.a=a
this.b=b
this.$ti=c},
fU:function fU(a,b){this.a=a
this.b=b},
bZ:function bZ(a){this.$ti=a},
fd:function fd(){},
dZ:function dZ(a,b){this.a=a
this.$ti=b},
h5:function h5(a,b){this.a=a
this.$ti=b},
dl:function dl(){},
fY:function fY(){},
cO:function cO(){},
eG:function eG(){},
pN(){throw A.a(A.V("Cannot modify unmodifiable Map"))},
tU(){throw A.a(A.V("Cannot modify constant Set"))},
rK(a){var s=v.mangledGlobalNames[a]
if(s!=null)return s
return"minified:"+a},
rC(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.aU.b(a)},
d(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.A(a)
return s},
cJ(a){var s,r=$.q6
if(r==null)r=$.q6=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
fO(a,b){var s,r=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(r==null)return null
s=r[3]
if(s!=null)return parseInt(a,10)
if(r[2]!=null)return parseInt(a,16)
return null},
uG(a){var s,r
if(!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(a))return null
s=parseFloat(a)
if(isNaN(s)){r=B.a.a3(a)
if(r==="NaN"||r==="+NaN"||r==="-NaN")return s
return null}return s},
fN(a){var s,r,q,p
if(a instanceof A.m)return A.aB(A.aW(a),null)
s=J.bM(a)
if(s===B.aH||s===B.aJ||t.ak.b(a)){r=B.S(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.aB(A.aW(a),null)},
q9(a){var s,r,q
if(a==null||typeof a=="number"||A.hI(a))return J.A(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.bU)return a.j(0)
if(a instanceof A.cW)return a.es(!0)
s=$.tr()
for(r=0;r<1;++r){q=s[r].kT(a)
if(q!=null)return q}return"Instance of '"+A.fN(a)+"'"},
uD(){if(!!self.location)return self.location.href
return null},
q5(a){var s,r,q,p,o=a.length
if(o<=500)return String.fromCharCode.apply(null,a)
for(s="",r=0;r<o;r=q){q=r+500
p=q<o?q:o
s+=String.fromCharCode.apply(null,a.slice(r,p))}return s},
uH(a){var s,r,q,p=A.c([],t.t)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.M)(a),++r){q=a[r]
if(!A.mY(q))throw A.a(A.eK(q))
if(q<=65535)p.push(q)
else if(q<=1114111){p.push(55296+(B.b.bK(q-65536,10)&1023))
p.push(56320+(q&1023))}else throw A.a(A.eK(q))}return A.q5(p)},
qa(a){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(!A.mY(q))throw A.a(A.eK(q))
if(q<0)throw A.a(A.eK(q))
if(q>65535)return A.uH(a)}return A.q5(a)},
uI(a,b,c){var s,r,q,p
if(c<=500&&b===0&&c===a.length)return String.fromCharCode.apply(null,a)
for(s=b,r="";s<c;s=q){q=s+500
p=q<c?q:c
r+=String.fromCharCode.apply(null,a.subarray(s,p))}return r},
al(a){var s
if(0<=a){if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.b.bK(s,10)|55296)>>>0,s&1023|56320)}}throw A.a(A.a5(a,0,1114111,null,null))},
uJ(a,b,c,d,e,f,g,h,i){var s,r,q,p=b-1
if(0<=a&&a<100){a+=400
p-=4800}s=B.b.a7(h,1000)
g+=B.b.V(h-s,1000)
r=i?Date.UTC(a,p,c,d,e,f,g):new Date(a,p,c,d,e,f,g).valueOf()
q=!0
if(!isNaN(r))if(!(r<-864e13))if(!(r>864e13))q=r===864e13&&s!==0
if(q)return null
return r},
ak(a){if(a.date===void 0)a.date=new Date(a.a)
return a.date},
dO(a){return a.c?A.ak(a).getUTCFullYear()+0:A.ak(a).getFullYear()+0},
kr(a){return a.c?A.ak(a).getUTCMonth()+1:A.ak(a).getMonth()+1},
kq(a){return a.c?A.ak(a).getUTCDate()+0:A.ak(a).getDate()+0},
oL(a){return a.c?A.ak(a).getUTCHours()+0:A.ak(a).getHours()+0},
oM(a){return a.c?A.ak(a).getUTCMinutes()+0:A.ak(a).getMinutes()+0},
q8(a){return a.c?A.ak(a).getUTCSeconds()+0:A.ak(a).getSeconds()+0},
q7(a){return a.c?A.ak(a).getUTCMilliseconds()+0:A.ak(a).getMilliseconds()+0},
uF(a){return B.b.a7((a.c?A.ak(a).getUTCDay()+0:A.ak(a).getDay()+0)+6,7)+1},
uE(a){var s=a.$thrownJsError
if(s==null)return null
return A.aM(s)},
qb(a,b){var s
if(a.$thrownJsError==null){s=new Error()
A.X(a,s)
a.$thrownJsError=s
s.stack=b.j(0)}},
pc(a,b){var s,r="index"
if(!A.mY(b))return new A.aP(!0,b,r,null)
s=J.a9(a)
if(b<0||b>=s)return A.fq(b,s,a,null,r)
return A.uL(b,r)},
xg(a,b,c){if(a>c)return A.a5(a,0,c,"start",null)
if(b!=null)if(b<a||b>c)return A.a5(b,a,c,"end",null)
return new A.aP(!0,b,"end",null)},
eK(a){return new A.aP(!0,a,null,null)},
a(a){return A.X(a,new Error())},
X(a,b){var s
if(a==null)a=new A.bm()
b.dartException=a
s=A.y4
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
y4(){return J.A(this.dartException)},
ao(a,b){throw A.X(a,b==null?new Error():b)},
a1(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.ao(A.wb(a,b,c),s)},
wb(a,b,c){var s,r,q,p,o,n,m,l,k
if(typeof b=="string")s=b
else{r="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
q=r.length
p=b
if(p>q){c=p/q|0
p%=q}s=r[p]}o=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
n=t.j.b(a)?"list":"ByteData"
m=a.$flags|0
l="a "
if((m&4)!==0)k="constant "
else if((m&2)!==0){k="unmodifiable "
l="an "}else k=(m&1)!==0?"fixed-length ":""
return new A.dX("'"+s+"': Cannot "+o+" "+l+k+n)},
M(a){throw A.a(A.T(a))},
bn(a){var s,r,q,p,o,n
a=A.rH(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.c([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.kY(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
kZ(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
qo(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
oD(a,b){var s=b==null,r=s?null:b.method
return new A.fv(a,r,s?null:b.receiver)},
Q(a){if(a==null)return new A.kh(a)
if(a instanceof A.dk)return A.bO(a,a.a)
if(typeof a!=="object")return a
if("dartException" in a)return A.bO(a,a.dartException)
return A.wW(a)},
bO(a,b){if(t.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
wW(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.b.bK(r,16)&8191)===10)switch(q){case 438:return A.bO(a,A.oD(A.d(s)+" (Error "+q+")",null))
case 445:case 5007:A.d(s)
return A.bO(a,new A.dL())}}if(a instanceof TypeError){p=$.rV()
o=$.rW()
n=$.rX()
m=$.rY()
l=$.t0()
k=$.t1()
j=$.t_()
$.rZ()
i=$.t3()
h=$.t2()
g=p.ac(s)
if(g!=null)return A.bO(a,A.oD(s,g))
else{g=o.ac(s)
if(g!=null){g.method="call"
return A.bO(a,A.oD(s,g))}else if(n.ac(s)!=null||m.ac(s)!=null||l.ac(s)!=null||k.ac(s)!=null||j.ac(s)!=null||m.ac(s)!=null||i.ac(s)!=null||h.ac(s)!=null)return A.bO(a,new A.dL())}return A.bO(a,new A.fX(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.dR()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.bO(a,new A.aP(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.dR()
return a},
aM(a){var s
if(a instanceof A.dk)return a.b
if(a==null)return new A.ep(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.ep(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
eN(a){if(a==null)return J.av(a)
if(typeof a=="object")return A.cJ(a)
return J.av(a)},
x8(a){if(typeof a=="number")return B.d.gB(a)
if(a instanceof A.ev)return A.cJ(a)
if(a instanceof A.cW)return a.gB(a)
return A.eN(a)},
rx(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.l(0,a[s],a[r])}return b},
xk(a,b){var s,r=a.length
for(s=0;s<r;++s)b.v(0,a[s])
return b},
wp(a,b,c,d,e,f){switch(b){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.a(A.a8("Unsupported number of arguments for wrapped closure"))},
d4(a,b){var s=a.$identity
if(!!s)return s
s=A.xa(a,b)
a.$identity=s
return s},
xa(a,b){var s
switch(b){case 0:s=a.$0
break
case 1:s=a.$1
break
case 2:s=a.$2
break
case 3:s=a.$3
break
case 4:s=a.$4
break
default:s=null}if(s!=null)return s.bind(a)
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.wp)},
tR(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.kL().constructor.prototype):Object.create(new A.db(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.pM(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.tN(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.pM(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
tN(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.a("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.tI)}throw A.a("Error in functionType of tearoff")},
tO(a,b,c,d){var s=A.pK
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
pM(a,b,c,d){if(c)return A.tQ(a,b,d)
return A.tO(b.length,d,a,b)},
tP(a,b,c,d){var s=A.pK,r=A.tJ
switch(b?-1:a){case 0:throw A.a(new A.fT("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
tQ(a,b,c){var s,r
if($.pI==null)$.pI=A.pH("interceptor")
if($.pJ==null)$.pJ=A.pH("receiver")
s=b.length
r=A.tP(s,c,a,b)
return r},
p9(a){return A.tR(a)},
tI(a,b){return A.eA(v.typeUniverse,A.aW(a.a),b)},
pK(a){return a.a},
tJ(a){return a.b},
pH(a){var s,r,q,p=new A.db("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.a(A.aw("Field name "+a+" not found.",null))},
rA(a){return v.getIsolateTag(a)},
op(){return v.G},
zm(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
xw(a){var s,r,q,p,o,n=$.rB.$1(a),m=$.nh[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.nx[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=$.rq.$2(a,n)
if(q!=null){m=$.nh[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.nx[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.nD(s)
$.nh[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.nx[n]=s
return s}if(p==="-"){o=A.nD(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.rF(a,s)
if(p==="*")throw A.a(A.qp(n))
if(v.leafTags[n]===true){o=A.nD(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.rF(a,s)},
rF(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.pg(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
nD(a){return J.pg(a,!1,null,!!a.$iax)},
xy(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.nD(s)
else return J.pg(s,c,null,null)},
xr(){if(!0===$.pd)return
$.pd=!0
A.xs()},
xs(){var s,r,q,p,o,n,m,l
$.nh=Object.create(null)
$.nx=Object.create(null)
A.xq()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.rG.$1(o)
if(n!=null){m=A.xy(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
xq(){var s,r,q,p,o,n,m=B.an()
m=A.d3(B.ao,A.d3(B.ap,A.d3(B.T,A.d3(B.T,A.d3(B.aq,A.d3(B.ar,A.d3(B.as(B.S),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.rB=new A.nr(p)
$.rq=new A.ns(o)
$.rG=new A.nt(n)},
d3(a,b){return a(b)||b},
vk(a,b){var s
for(s=0;s<a.length;++s)if(!J.k(a[s],b[s]))return!1
return!0},
xe(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
pZ(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.a(A.W("Illegal RegExp pattern ("+String(o)+")",a,null))},
y0(a,b,c){var s=a.indexOf(b,c)
return s>=0},
xh(a){if(a.indexOf("$",0)>=0)return a.replace(/\$/g,"$$$$")
return a},
rH(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
eO(a,b,c){var s=A.y1(a,b,c)
return s},
y1(a,b,c){var s,r,q
if(b===""){if(a==="")return c
s=a.length
for(r=c,q=0;q<s;++q)r=r+a[q]+c
return r.charCodeAt(0)==0?r:r}if(a.indexOf(b,0)<0)return a
if(a.length<500||c.indexOf("$",0)>=0)return a.split(b).join(c)
return a.replace(new RegExp(A.rH(b),"g"),A.xh(c))},
y2(a,b,c,d){var s=a.indexOf(b,d)
if(s<0)return a
return A.rJ(a,s,s+b.length,c)},
rJ(a,b,c,d){return a.substring(0,b)+d+a.substring(c)},
aG:function aG(a,b){this.a=a
this.b=b},
hq:function hq(a,b){this.a=a
this.b=b},
bq:function bq(a,b){this.a=a
this.b=b},
em:function em(a,b,c){this.a=a
this.b=b
this.c=c},
en:function en(a){this.a=a},
cu:function cu(){},
ae:function ae(a,b,c){this.a=a
this.b=b
this.$ti=c},
ci:function ci(a,b){this.a=a
this.$ti=b},
bH:function bH(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
dq:function dq(a,b){this.a=a
this.$ti=b},
de:function de(){},
bW:function bW(a,b,c){this.a=a
this.b=b
this.$ti=c},
dr:function dr(a,b){this.a=a
this.$ti=b},
dQ:function dQ(){},
kY:function kY(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
dL:function dL(){},
fv:function fv(a,b,c){this.a=a
this.b=b
this.c=c},
fX:function fX(a){this.a=a},
kh:function kh(a){this.a=a},
dk:function dk(a,b){this.a=a
this.b=b},
ep:function ep(a){this.a=a
this.b=null},
bU:function bU(){},
iE:function iE(){},
iF:function iF(){},
kQ:function kQ(){},
kL:function kL(){},
db:function db(a,b){this.a=a
this.b=b},
fT:function fT(a){this.a=a},
aE:function aE(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
jF:function jF(a,b){this.a=a
this.b=b},
k_:function k_(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
U:function U(a,b){this.a=a
this.$ti=b},
cA:function cA(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
ba:function ba(a,b){this.a=a
this.$ti=b},
cB:function cB(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
dy:function dy(a,b){this.a=a
this.$ti=b},
fy:function fy(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
c5:function c5(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
nr:function nr(a){this.a=a},
ns:function ns(a){this.a=a},
nt:function nt(a){this.a=a},
cW:function cW(){},
hn:function hn(){},
ho:function ho(){},
hp:function hp(){},
fu:function fu(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=null},
eh:function eh(a){this.b=a},
h6:function h6(a,b,c){this.a=a
this.b=b
this.c=c},
lg:function lg(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
dS:function dS(a,b){this.a=a
this.c=b},
hv:function hv(a,b,c){this.a=a
this.b=b
this.c=c},
md:function md(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
y3(a){throw A.X(A.q0(a),new Error())},
K(){throw A.X(A.oF(""),new Error())},
oq(){throw A.X(A.uo(""),new Error())},
Y(){throw A.X(A.q0(""),new Error())},
e4(a){var s=new A.lv(a)
return s.b=s},
lv:function lv(a){this.a=a
this.b=null},
mF(a,b,c){},
r0(a){return a},
uv(a,b,c){var s
A.mF(a,b,c)
s=new DataView(a,b)
return s},
uw(a){return new Int8Array(a)},
ux(a){return new Uint16Array(a)},
uy(a){return new Uint8Array(a)},
uz(a,b,c){A.mF(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
br(a,b,c){if(a>>>0!==a||a>=c)throw A.a(A.pc(b,a))},
w6(a,b,c){var s
if(!(a>>>0!==a))s=b>>>0!==b||a>b||b>c
else s=!0
if(s)throw A.a(A.xg(a,b,c))
return b},
cF:function cF(){},
cE:function cE(){},
dI:function dI(){},
hz:function hz(a){this.a=a},
dG:function dG(){},
cG:function cG(){},
dH:function dH(){},
ay:function ay(){},
fB:function fB(){},
fC:function fC(){},
fD:function fD(){},
fE:function fE(){},
fF:function fF(){},
dJ:function dJ(){},
fG:function fG(){},
dK:function dK(){},
bd:function bd(){},
ei:function ei(){},
ej:function ej(){},
ek:function ek(){},
el:function el(){},
oO(a,b){var s=b.c
return s==null?b.c=A.ey(a,"I",[b.x]):s},
qc(a){var s=a.w
if(s===6||s===7)return A.qc(a.x)
return s===11||s===12},
uP(a){return a.as},
xO(a,b){var s,r=b.length
for(s=0;s<r;++s)if(!a[s].b(b[s]))return!1
return!0},
a7(a){return A.ml(v.typeUniverse,a,!1)},
cm(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.cm(a1,s,a3,a4)
if(r===s)return a2
return A.qI(a1,r,!0)
case 7:s=a2.x
r=A.cm(a1,s,a3,a4)
if(r===s)return a2
return A.qH(a1,r,!0)
case 8:q=a2.y
p=A.d2(a1,q,a3,a4)
if(p===q)return a2
return A.ey(a1,a2.x,p)
case 9:o=a2.x
n=A.cm(a1,o,a3,a4)
m=a2.y
l=A.d2(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.oY(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.d2(a1,j,a3,a4)
if(i===j)return a2
return A.qJ(a1,k,i)
case 11:h=a2.x
g=A.cm(a1,h,a3,a4)
f=a2.y
e=A.wR(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.qG(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.d2(a1,d,a3,a4)
o=a2.x
n=A.cm(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.oZ(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.a(A.bP("Attempted to substitute unexpected RTI kind "+a0))}},
d2(a,b,c,d){var s,r,q,p,o=b.length,n=A.mr(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.cm(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
wS(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.mr(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.cm(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
wR(a,b,c,d){var s,r=b.a,q=A.d2(a,r,c,d),p=b.b,o=A.d2(a,p,c,d),n=b.c,m=A.wS(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.he()
s.a=q
s.b=o
s.c=m
return s},
c(a,b){a[v.arrayRti]=b
return a},
pa(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.xn(s)
return a.$S()}return null},
xt(a,b){var s
if(A.qc(b))if(a instanceof A.bU){s=A.pa(a)
if(s!=null)return s}return A.aW(a)},
aW(a){if(a instanceof A.m)return A.n(a)
if(Array.isArray(a))return A.aV(a)
return A.p4(J.bM(a))},
aV(a){var s=a[v.arrayRti],r=t.r
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
n(a){var s=a.$ti
return s!=null?s:A.p4(a)},
p4(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.wn(a,s)},
wn(a,b){var s=a instanceof A.bU?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.vv(v.typeUniverse,s.name)
b.$ccache=r
return r},
xn(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.ml(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
np(a){return A.as(A.n(a))},
p7(a){var s
if(a instanceof A.cW)return a.e_()
s=a instanceof A.bU?A.pa(a):null
if(s!=null)return s
if(t.dm.b(a))return J.pD(a).a
if(Array.isArray(a))return A.aV(a)
return A.aW(a)},
as(a){var s=a.r
return s==null?a.r=new A.ev(a):s},
xi(a,b){var s,r,q=b,p=q.length
if(p===0)return t.bQ
s=A.eA(v.typeUniverse,A.p7(q[0]),"@<0>")
for(r=1;r<p;++r)s=A.qK(v.typeUniverse,s,A.p7(q[r]))
return A.eA(v.typeUniverse,s,a)},
aN(a){return A.as(A.ml(v.typeUniverse,a,!1))},
wm(a){var s=this
s.b=A.wP(s)
return s.b(a)},
wP(a){var s,r,q,p
if(a===t.K)return A.wx
if(A.cp(a))return A.wB
s=a.w
if(s===6)return A.wh
if(s===1)return A.r7
if(s===7)return A.wr
r=A.wN(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.cp)){a.f="$i"+q
if(q==="v")return A.wv
if(a===t.m)return A.wu
return A.wA}}else if(s===10){p=A.xe(a.x,a.y)
return p==null?A.r7:p}return A.wf},
wN(a){if(a.w===8){if(a===t.S)return A.mY
if(a===t.i||a===t.n)return A.ww
if(a===t.N)return A.wz
if(a===t.y)return A.hI}return null},
wl(a){var s=this,r=A.we
if(A.cp(s))r=A.vU
else if(s===t.K)r=A.vT
else if(A.d5(s)){r=A.wg
if(s===t.h6)r=A.vR
else if(s===t.dk)r=A.aJ
else if(s===t.fQ)r=A.vO
else if(s===t.cg)r=A.vS
else if(s===t.cD)r=A.hE
else if(s===t.bX)r=A.qX}else if(s===t.S)r=A.vQ
else if(s===t.N)r=A.aI
else if(s===t.y)r=A.mw
else if(s===t.n)r=A.hF
else if(s===t.i)r=A.vP
else if(s===t.m)r=A.aa
s.a=r
return s.a(a)},
wf(a){var s=this
if(a==null)return A.d5(s)
return A.xv(v.typeUniverse,A.xt(a,s),s)},
wh(a){if(a==null)return!0
return this.x.b(a)},
wA(a){var s,r=this
if(a==null)return A.d5(r)
s=r.f
if(a instanceof A.m)return!!a[s]
return!!J.bM(a)[s]},
wv(a){var s,r=this
if(a==null)return A.d5(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.m)return!!a[s]
return!!J.bM(a)[s]},
wu(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.m)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
r6(a){if(typeof a=="object"){if(a instanceof A.m)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
we(a){var s=this
if(a==null){if(A.d5(s))return a}else if(s.b(a))return a
throw A.X(A.r1(a,s),new Error())},
wg(a){var s=this
if(a==null||s.b(a))return a
throw A.X(A.r1(a,s),new Error())},
r1(a,b){return new A.ew("TypeError: "+A.qw(a,A.aB(b,null)))},
qw(a,b){return A.fh(a)+": type '"+A.aB(A.p7(a),null)+"' is not a subtype of type '"+b+"'"},
aH(a,b){return new A.ew("TypeError: "+A.qw(a,b))},
wr(a){var s=this
return s.x.b(a)||A.oO(v.typeUniverse,s).b(a)},
wx(a){return a!=null},
vT(a){if(a!=null)return a
throw A.X(A.aH(a,"Object"),new Error())},
wB(a){return!0},
vU(a){return a},
r7(a){return!1},
hI(a){return!0===a||!1===a},
mw(a){if(!0===a)return!0
if(!1===a)return!1
throw A.X(A.aH(a,"bool"),new Error())},
vO(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.X(A.aH(a,"bool?"),new Error())},
vP(a){if(typeof a=="number")return a
throw A.X(A.aH(a,"double"),new Error())},
hE(a){if(typeof a=="number")return a
if(a==null)return a
throw A.X(A.aH(a,"double?"),new Error())},
mY(a){return typeof a=="number"&&Math.floor(a)===a},
vQ(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.X(A.aH(a,"int"),new Error())},
vR(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.X(A.aH(a,"int?"),new Error())},
ww(a){return typeof a=="number"},
hF(a){if(typeof a=="number")return a
throw A.X(A.aH(a,"num"),new Error())},
vS(a){if(typeof a=="number")return a
if(a==null)return a
throw A.X(A.aH(a,"num?"),new Error())},
wz(a){return typeof a=="string"},
aI(a){if(typeof a=="string")return a
throw A.X(A.aH(a,"String"),new Error())},
aJ(a){if(typeof a=="string")return a
if(a==null)return a
throw A.X(A.aH(a,"String?"),new Error())},
aa(a){if(A.r6(a))return a
throw A.X(A.aH(a,"JSObject"),new Error())},
qX(a){if(a==null)return a
if(A.r6(a))return a
throw A.X(A.aH(a,"JSObject?"),new Error())},
rl(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.aB(a[q],b)
return s},
wH(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.rl(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.aB(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
r3(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=", ",a0=null
if(a3!=null){s=a3.length
if(a2==null)a2=A.c([],t.s)
else a0=a2.length
r=a2.length
for(q=s;q>0;--q)a2.push("T"+(r+q))
for(p=t.X,o="<",n="",q=0;q<s;++q,n=a){o=o+n+a2[a2.length-1-q]
m=a3[q]
l=m.w
if(!(l===2||l===3||l===4||l===5||m===p))o+=" extends "+A.aB(m,a2)}o+=">"}else o=""
p=a1.x
k=a1.y
j=k.a
i=j.length
h=k.b
g=h.length
f=k.c
e=f.length
d=A.aB(p,a2)
for(c="",b="",q=0;q<i;++q,b=a)c+=b+A.aB(j[q],a2)
if(g>0){c+=b+"["
for(b="",q=0;q<g;++q,b=a)c+=b+A.aB(h[q],a2)
c+="]"}if(e>0){c+=b+"{"
for(b="",q=0;q<e;q+=3,b=a){c+=b
if(f[q+1])c+="required "
c+=A.aB(f[q+2],a2)+" "+f[q]}c+="}"}if(a0!=null){a2.toString
a2.length=a0}return o+"("+c+") => "+d},
aB(a,b){var s,r,q,p,o,n,m=a.w
if(m===5)return"erased"
if(m===2)return"dynamic"
if(m===3)return"void"
if(m===1)return"Never"
if(m===4)return"any"
if(m===6){s=a.x
r=A.aB(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(m===7)return"FutureOr<"+A.aB(a.x,b)+">"
if(m===8){p=A.wV(a.x)
o=a.y
return o.length>0?p+("<"+A.rl(o,b)+">"):p}if(m===10)return A.wH(a,b)
if(m===11)return A.r3(a,b,null)
if(m===12)return A.r3(a.x,b,a.y)
if(m===13){n=a.x
return b[b.length-1-n]}return"?"},
wV(a){var s=v.mangledGlobalNames[a]
if(s!=null)return s
return"minified:"+a},
vw(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
vv(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.ml(a,b,!1)
else if(typeof m=="number"){s=m
r=A.ez(a,5,"#")
q=A.mr(s)
for(p=0;p<s;++p)q[p]=r
o=A.ey(a,b,q)
n[b]=o
return o}else return m},
vu(a,b){return A.qU(a.tR,b)},
vt(a,b){return A.qU(a.eT,b)},
ml(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.qC(A.qA(a,null,b,!1))
r.set(b,s)
return s},
eA(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.qC(A.qA(a,b,c,!0))
q.set(c,r)
return r},
qK(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.oY(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
bJ(a,b){b.a=A.wl
b.b=A.wm
return b},
ez(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.aR(null,null)
s.w=b
s.as=c
r=A.bJ(a,s)
a.eC.set(c,r)
return r},
qI(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.vr(a,b,r,c)
a.eC.set(r,s)
return s},
vr(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.cp(b))if(!(b===t.b||b===t.T))if(s!==6)r=s===7&&A.d5(b.x)
if(r)return b
else if(s===1)return t.b}q=new A.aR(null,null)
q.w=6
q.x=b
q.as=c
return A.bJ(a,q)},
qH(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.vp(a,b,r,c)
a.eC.set(r,s)
return s},
vp(a,b,c,d){var s,r
if(d){s=b.w
if(A.cp(b)||b===t.K)return b
else if(s===1)return A.ey(a,"I",[b])
else if(b===t.b||b===t.T)return t.bH}r=new A.aR(null,null)
r.w=7
r.x=b
r.as=c
return A.bJ(a,r)},
vs(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.aR(null,null)
s.w=13
s.x=b
s.as=q
r=A.bJ(a,s)
a.eC.set(q,r)
return r},
ex(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
vo(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
ey(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.ex(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.aR(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.bJ(a,r)
a.eC.set(p,q)
return q},
oY(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.ex(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.aR(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.bJ(a,o)
a.eC.set(q,n)
return n},
qJ(a,b,c){var s,r,q="+"+(b+"("+A.ex(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.aR(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.bJ(a,s)
a.eC.set(q,r)
return r},
qG(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.ex(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.ex(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.vo(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.aR(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.bJ(a,p)
a.eC.set(r,o)
return o},
oZ(a,b,c,d){var s,r=b.as+("<"+A.ex(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.vq(a,b,c,r,d)
a.eC.set(r,s)
return s},
vq(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.mr(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.cm(a,b,r,0)
m=A.d2(a,c,r,0)
return A.oZ(a,n,m,c!==m)}}l=new A.aR(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.bJ(a,l)},
qA(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
qC(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.vf(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.qB(a,r,l,k,!1)
else if(q===46)r=A.qB(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.cl(a.u,a.e,k.pop()))
break
case 94:k.push(A.vs(a.u,k.pop()))
break
case 35:k.push(A.ez(a.u,5,"#"))
break
case 64:k.push(A.ez(a.u,2,"@"))
break
case 126:k.push(A.ez(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.vh(a,k)
break
case 38:A.vg(a,k)
break
case 63:p=a.u
k.push(A.qI(p,A.cl(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.qH(p,A.cl(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.ve(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.qD(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.vj(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-2)
break
case 43:n=l.indexOf("(",r)
k.push(l.substring(r,n))
k.push(-4)
k.push(a.p)
a.p=k.length
r=n+1
break
default:throw"Bad character "+q}}}m=k.pop()
return A.cl(a.u,a.e,m)},
vf(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
qB(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.vw(s,o.x)[p]
if(n==null)A.ao('No "'+p+'" in "'+A.uP(o)+'"')
d.push(A.eA(s,o,n))}else d.push(p)
return m},
vh(a,b){var s,r=a.u,q=A.qz(a,b),p=b.pop()
if(typeof p=="string")b.push(A.ey(r,p,q))
else{s=A.cl(r,a.e,p)
switch(s.w){case 11:b.push(A.oZ(r,s,q,a.n))
break
default:b.push(A.oY(r,s,q))
break}}},
ve(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.qz(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.cl(p,a.e,o)
q=new A.he()
q.a=s
q.b=n
q.c=m
b.push(A.qG(p,r,q))
return
case-4:b.push(A.qJ(p,b.pop(),s))
return
default:throw A.a(A.bP("Unexpected state under `()`: "+A.d(o)))}},
vg(a,b){var s=b.pop()
if(0===s){b.push(A.ez(a.u,1,"0&"))
return}if(1===s){b.push(A.ez(a.u,4,"1&"))
return}throw A.a(A.bP("Unexpected extended operation "+A.d(s)))},
qz(a,b){var s=b.splice(a.p)
A.qD(a.u,a.e,s)
a.p=b.pop()
return s},
cl(a,b,c){if(typeof c=="string")return A.ey(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.vi(a,b,c)}else return c},
qD(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.cl(a,b,c[s])},
vj(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.cl(a,b,c[s])},
vi(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.a(A.bP("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.a(A.bP("Bad index "+c+" for "+b.j(0)))},
xv(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.a6(a,b,null,c,null)
r.set(c,s)}return s},
a6(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.cp(d))return!0
s=b.w
if(s===4)return!0
if(A.cp(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.a6(a,c[b.x],c,d,e))return!0
q=d.w
p=t.b
if(b===p||b===t.T){if(q===7)return A.a6(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.a6(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.a6(a,b.x,c,d,e))return!1
return A.a6(a,A.oO(a,b),c,d,e)}if(s===6)return A.a6(a,p,c,d,e)&&A.a6(a,b.x,c,d,e)
if(q===7){if(A.a6(a,b,c,d.x,e))return!0
return A.a6(a,b,c,A.oO(a,d),e)}if(q===6)return A.a6(a,b,c,p,e)||A.a6(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.b8)return!0
o=s===10
if(o&&d===t.fl)return!0
if(q===12){if(b===t.L)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!A.a6(a,j,c,i,e)||!A.a6(a,i,e,j,c))return!1}return A.r5(a,b.x,c,d.x,e)}if(q===11){if(b===t.L)return!0
if(p)return!1
return A.r5(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.wt(a,b,c,d,e)}if(o&&q===10)return A.wy(a,b,c,d,e)
return!1},
r5(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.a6(a3,a4.x,a5,a6.x,a7))return!1
s=a4.y
r=a6.y
q=s.a
p=r.a
o=q.length
n=p.length
if(o>n)return!1
m=n-o
l=s.b
k=r.b
j=l.length
i=k.length
if(o+j<n+i)return!1
for(h=0;h<o;++h){g=q[h]
if(!A.a6(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.a6(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.a6(a3,k[h],a7,g,a5))return!1}f=s.c
e=r.c
d=f.length
c=e.length
for(b=0,a=0;a<c;a+=3){a0=e[a]
for(;;){if(b>=d)return!1
a1=f[b]
b+=3
if(a0<a1)return!1
a2=f[b-2]
if(a1<a0){if(a2)return!1
continue}g=e[a+1]
if(a2&&!g)return!1
g=f[b-1]
if(!A.a6(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
wt(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.eA(a,b,r[o])
return A.qW(a,p,null,c,d.y,e)}return A.qW(a,b.y,null,c,d.y,e)},
qW(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.a6(a,b[s],d,e[s],f))return!1
return!0},
wy(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.a6(a,r[s],c,q[s],e))return!1
return!0},
d5(a){var s=a.w,r=!0
if(!(a===t.b||a===t.T))if(!A.cp(a))if(s!==6)r=s===7&&A.d5(a.x)
return r},
cp(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.X},
qU(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
mr(a){return a>0?new Array(a):v.typeUniverse.sEA},
aR:function aR(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
he:function he(){this.c=this.b=this.a=null},
ev:function ev(a){this.a=a},
hd:function hd(){},
ew:function ew(a){this.a=a},
xo(a,b){var s,r
if(B.a.E(a,"Digit"))return a.charCodeAt(5)
s=b.charCodeAt(0)
if(b.length<=1)r=!(s>=32&&s<=127)
else r=!0
if(r){r=B.a3.h(0,a)
return r==null?null:r.charCodeAt(0)}if(!(s>=$.tg()&&s<=$.th()))r=s>=$.tn()&&s<=$.to()
else r=!0
if(r)return b.toLowerCase().charCodeAt(0)
return null},
vl(a){var s=B.a3.gaf(),r=A.i(t.S,t.N)
r.jo(A.k5(s,new A.mg(),s.$ti.i("f.E"),t.F))
return new A.mf(a,r)},
wU(a){var s,r,q,p,o=a.fj(),n=A.i(t.N,t.S)
for(s=a.a,r=0;r<o;++r){q=a.kI()
p=a.c
a.c=p+1
n.l(0,q,s.charCodeAt(p))}return n},
pi(a){var s,r,q,p,o=A.vl(a),n=o.fj(),m=A.i(t.N,t.g6)
for(s=o.a,r=o.b,q=0;q<n;++q){p=o.c
o.c=p+1
p=r.h(0,s.charCodeAt(p))
p.toString
m.l(0,p,A.wU(o))}return m},
w5(a){if(a==null||a.length>=2)return null
return a.toLowerCase().charCodeAt(0)},
mf:function mf(a,b){this.a=a
this.b=b
this.c=0},
mg:function mg(){},
dC:function dC(a){this.a=a},
v3(){var s,r,q
if(self.scheduleImmediate!=null)return A.x1()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.d4(new A.li(s),1)).observe(r,{childList:true})
return new A.lh(s,r,q)}else if(self.setImmediate!=null)return A.x2()
return A.x3()},
v4(a){self.scheduleImmediate(A.d4(new A.lj(a),0))},
v5(a){self.setImmediate(A.d4(new A.lk(a),0))},
v6(a){A.oR(B.y,a)},
oR(a,b){var s=B.b.V(a.a,1000)
return A.vm(s<0?0:s,b)},
ql(a,b){var s=B.b.V(a.a,1000)
return A.vn(s<0?0:s,b)},
vm(a,b){var s=new A.eu(!0)
s.hb(a,b)
return s},
vn(a,b){var s=new A.eu(!1)
s.hc(a,b)
return s},
t(a){return new A.e_(new A.C($.x,a.i("C<0>")),a.i("e_<0>"))},
r(a,b){a.$2(0,null)
b.b=!0
return b.a},
j(a,b){A.vV(a,b)},
q(a,b){b.aF(a)},
p(a,b){b.cS(A.Q(a),A.aM(a))},
vV(a,b){var s,r,q=new A.mx(b),p=new A.my(b)
if(a instanceof A.C)a.er(q,p,t.z)
else{s=t.z
if(a instanceof A.C)a.bp(q,p,s)
else{r=new A.C($.x,t.eI)
r.a=8
r.c=a
r.er(q,p,s)}}},
u(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(r){e=r
d=c}}}}(a,1)
return $.x.da(new A.nc(s))},
qF(a,b,c){return 0},
i9(a){var s
if(t.C.b(a)){s=a.gb4()
if(s!=null)return s}return B.x},
oA(a,b){var s=a==null?b.a(a):a,r=new A.C($.x,b.i("C<0>"))
r.aB(s)
return r},
uc(a,b){var s
if(!b.b(null))throw A.a(A.cq(null,"computation","The type parameter is not nullable"))
s=new A.C($.x,b.i("C<0>"))
A.aT(a,new A.jr(null,s,b))
return s},
oB(a,b){var s,r,q,p,o,n,m,l,k,j,i,h={},g=null,f=!1,e=new A.C($.x,b.i("C<v<0>>"))
h.a=null
h.b=0
h.c=h.d=null
s=new A.jt(h,g,f,e)
try{for(n=a.length,m=t.b,l=0,k=0;l<a.length;a.length===n||(0,A.M)(a),++l){r=a[l]
q=k
r.bp(new A.js(h,q,e,b,g,f),s,m)
k=++h.b}if(k===0){n=e
n.bA(A.c([],b.i("o<0>")))
return n}h.a=A.c6(k,null,!1,b.i("0?"))}catch(j){p=A.Q(j)
o=A.aM(j)
if(h.b===0||f){n=e
m=p
k=o
i=A.r4(m,k)
m=new A.ad(m,k==null?A.i9(m):k)
n.bx(m)
return n}else{h.d=p
h.c=o}}return e},
r4(a,b){if($.x===B.h)return null
return null},
wo(a,b){if($.x!==B.h)A.r4(a,b)
if(b==null)if(t.C.b(a)){b=a.gb4()
if(b==null){A.qb(a,B.x)
b=B.x}}else b=B.x
else if(t.C.b(a))A.qb(a,b)
return new A.ad(a,b)},
vb(a,b){var s=new A.C($.x,b.i("C<0>"))
s.a=8
s.c=a
return s},
oT(a,b,c){var s,r,q,p={},o=p.a=a
while(s=o.a,(s&4)!==0){o=o.c
p.a=o}if(o===b){s=A.uT()
b.bx(new A.ad(new A.aP(!0,o,null,"Cannot complete a future with itself"),s))
return}r=b.a&1
s=o.a=s|r
if((s&24)===0){q=b.c
b.a=b.a&1|4
b.c=o
o.ee(q)
return}if(!c)if(b.c==null)o=(s&16)===0||r!==0
else o=!1
else o=!0
if(o){q=b.bc()
b.by(p.a)
A.cg(b,q)
return}b.a^=2
A.d1(null,null,b.b,new A.lE(p,b))},
cg(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g={},f=g.a=a
for(;;){s={}
r=f.a
q=(r&16)===0
p=!q
if(b==null){if(p&&(r&1)===0){f=f.c
A.hJ(f.a,f.b)}return}s.a=b
o=b.a
for(f=b;o!=null;f=o,o=n){f.a=null
A.cg(g.a,f)
s.a=o
n=o.a}r=g.a
m=r.c
s.b=p
s.c=m
if(q){l=f.c
l=(l&1)!==0||(l&15)===8}else l=!0
if(l){k=f.b.b
if(p){r=r.b===k
r=!(r||r)}else r=!1
if(r){A.hJ(m.a,m.b)
return}j=$.x
if(j!==k)$.x=k
else j=null
f=f.c
if((f&15)===8)new A.lI(s,g,p).$0()
else if(q){if((f&1)!==0)new A.lH(s,m).$0()}else if((f&2)!==0)new A.lG(g,s).$0()
if(j!=null)$.x=j
f=s.c
if(f instanceof A.C){r=s.a.$ti
r=r.i("I<2>").b(f)||!r.y[1].b(f)}else r=!1
if(r){i=s.a.b
if((f.a&24)!==0){h=i.c
i.c=null
b=i.bJ(h)
i.a=f.a&30|i.a&1
i.c=f.c
g.a=f
continue}else A.oT(f,i,!0)
return}}i=s.a.b
h=i.c
i.c=null
b=i.bJ(h)
f=s.b
r=s.c
if(!f){i.a=8
i.c=r}else{i.a=i.a&1|16
i.c=r}g.a=i
f=i}},
rh(a,b){if(t.U.b(a))return b.da(a)
if(t.bI.b(a))return a
throw A.a(A.cq(a,"onError",u.c))},
wD(){var s,r
for(s=$.d0;s!=null;s=$.d0){$.eJ=null
r=s.b
$.d0=r
if(r==null)$.eI=null
s.a.$0()}},
wQ(){$.p5=!0
try{A.wD()}finally{$.eJ=null
$.p5=!1
if($.d0!=null)$.pn().$1(A.rr())}},
ro(a){var s=new A.h7(a),r=$.eI
if(r==null){$.d0=$.eI=s
if(!$.p5)$.pn().$1(A.rr())}else $.eI=r.b=s},
wL(a){var s,r,q,p=$.d0
if(p==null){A.ro(a)
$.eJ=$.eI
return}s=new A.h7(a)
r=$.eJ
if(r==null){s.b=p
$.d0=$.eJ=s}else{q=r.b
s.b=q
$.eJ=r.b=s
if(q==null)$.eI=s}},
rI(a){var s=null,r=$.x
if(B.h===r){A.d1(s,s,B.h,a)
return}A.d1(s,s,r,r.cR(a))},
yw(a){A.eL(a,"stream",t.K)
return new A.hu()},
cN(a,b){var s=null
return a?new A.et(s,s,b.i("et<0>")):new A.e0(s,s,b.i("e0<0>"))},
rm(a){return},
v8(a,b){if(b==null)b=A.x5()
if(t.da.b(b))return a.da(b)
if(t.d5.b(b))return b
throw A.a(A.aw("handleError callback must take either an Object (the error), or both an Object (the error) and a StackTrace.",null))},
wG(a,b){A.hJ(a,b)},
wF(){},
aT(a,b){var s=$.x
if(s===B.h)return A.oR(a,b)
return A.oR(a,s.cR(b))},
uZ(a,b){var s=$.x
if(s===B.h)return A.ql(a,b)
return A.ql(a,s.eJ(b,t.p))},
hJ(a,b){A.wL(new A.n8(a,b))},
rj(a,b,c,d){var s,r=$.x
if(r===c)return d.$0()
$.x=c
s=r
try{r=d.$0()
return r}finally{$.x=s}},
rk(a,b,c,d,e){var s,r=$.x
if(r===c)return d.$1(e)
$.x=c
s=r
try{r=d.$1(e)
return r}finally{$.x=s}},
wK(a,b,c,d,e,f){var s,r=$.x
if(r===c)return d.$2(e,f)
$.x=c
s=r
try{r=d.$2(e,f)
return r}finally{$.x=s}},
d1(a,b,c,d){if(B.h!==c){d=c.cR(d)
d=d}A.ro(d)},
li:function li(a){this.a=a},
lh:function lh(a,b,c){this.a=a
this.b=b
this.c=c},
lj:function lj(a){this.a=a},
lk:function lk(a){this.a=a},
eu:function eu(a){this.a=a
this.b=null
this.c=0},
mk:function mk(a,b){this.a=a
this.b=b},
mj:function mj(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
e_:function e_(a,b){this.a=a
this.b=!1
this.$ti=b},
mx:function mx(a){this.a=a},
my:function my(a){this.a=a},
nc:function nc(a){this.a=a},
hx:function hx(a){var _=this
_.a=a
_.e=_.d=_.c=_.b=null},
cY:function cY(a,b){this.a=a
this.$ti=b},
ad:function ad(a,b){this.a=a
this.b=b},
P:function P(a,b){this.a=a
this.$ti=b},
cR:function cR(a,b,c,d,e,f){var _=this
_.ay=0
_.CW=_.ch=null
_.w=a
_.a=b
_.c=c
_.d=d
_.e=e
_.r=_.f=null
_.$ti=f},
cd:function cd(){},
et:function et(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.r=_.e=_.d=null
_.$ti=c},
mh:function mh(a,b){this.a=a
this.b=b},
mi:function mi(a){this.a=a},
e0:function e0(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.r=_.e=_.d=null
_.$ti=c},
jr:function jr(a,b,c){this.a=a
this.b=b
this.c=c},
jt:function jt(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
js:function js(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
e5:function e5(){},
aA:function aA(a,b){this.a=a
this.$ti=b},
bG:function bG(a,b,c,d,e){var _=this
_.a=null
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
C:function C(a,b){var _=this
_.a=0
_.b=a
_.c=null
_.$ti=b},
lB:function lB(a,b){this.a=a
this.b=b},
lF:function lF(a,b){this.a=a
this.b=b},
lE:function lE(a,b){this.a=a
this.b=b},
lD:function lD(a,b){this.a=a
this.b=b},
lC:function lC(a,b){this.a=a
this.b=b},
lI:function lI(a,b,c){this.a=a
this.b=b
this.c=c},
lJ:function lJ(a,b){this.a=a
this.b=b},
lK:function lK(a){this.a=a},
lH:function lH(a,b){this.a=a
this.b=b},
lG:function lG(a,b){this.a=a
this.b=b},
h7:function h7(a){this.a=a
this.b=null},
cM:function cM(){},
kM:function kM(a,b){this.a=a
this.b=b},
kN:function kN(a,b){this.a=a
this.b=b},
e6:function e6(){},
e7:function e7(){},
bo:function bo(){},
ls:function ls(a){this.a=a},
er:function er(){},
hb:function hb(){},
e8:function e8(a){this.b=a
this.a=null},
lx:function lx(){},
hm:function hm(){this.a=0
this.c=this.b=null},
lW:function lW(a,b){this.a=a
this.b=b},
cT:function cT(a){this.a=1
this.b=a
this.c=null},
hu:function hu(){},
mu:function mu(){},
m8:function m8(){},
mc:function mc(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
m9:function m9(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
ma:function ma(a,b){this.a=a
this.b=b},
mb:function mb(a,b,c){this.a=a
this.b=b
this.c=c},
n8:function n8(a,b){this.a=a
this.b=b},
oU(a,b){var s=a[b]
return s===a?null:s},
oW(a,b,c){if(c==null)a[b]=a
else a[b]=c},
oV(){var s=Object.create(null)
A.oW(s,"<non-identifier-key>",s)
delete s["<non-identifier-key>"]
return s},
up(a,b){return new A.aE(a.i("@<0>").G(b).i("aE<1,2>"))},
ai(a,b,c){return A.rx(a,new A.aE(b.i("@<0>").G(c).i("aE<1,2>")))},
i(a,b){return new A.aE(a.i("@<0>").G(b).i("aE<1,2>"))},
ur(a){return new A.bp(a.i("bp<0>"))},
dz(a){return new A.bp(a.i("bp<0>"))},
oG(a,b){return A.xk(a,new A.bp(b.i("bp<0>")))},
oX(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
qy(a,b,c){var s=new A.cU(a,b,c.i("cU<0>"))
s.c=a.e
return s},
uq(a,b,c){var s=A.up(b,c)
a.J(0,new A.k0(s,b,c))
return s},
oI(a){var s,r
if(A.pf(a))return"{...}"
s=new A.a_("")
try{r={}
$.cn.push(a)
s.a+="{"
r.a=!0
a.J(0,new A.k4(r,s))
s.a+="}"}finally{$.cn.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
dB(a,b){return new A.dA(A.c6(A.us(a),null,!1,b.i("0?")),b.i("dA<0>"))},
us(a){if(a==null||a<8)return 8
else if((a&a-1)>>>0!==0)return A.ut(a)
return a},
ut(a){var s
a=(a<<1>>>0)-1
for(;;a=s){s=(a&a-1)>>>0
if(s===0)return a}},
ed:function ed(){},
lN:function lN(a){this.a=a},
ee:function ee(a){var _=this
_.a=0
_.e=_.d=_.c=_.b=null
_.$ti=a},
ch:function ch(a,b){this.a=a
this.$ti=b},
hg:function hg(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bp:function bp(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
lV:function lV(a){this.a=a
this.c=this.b=null},
cU:function cU(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
k0:function k0(a,b,c){this.a=a
this.b=b
this.c=c},
y:function y(){},
F:function F(){},
k3:function k3(a){this.a=a},
k4:function k4(a,b){this.a=a
this.b=b},
eg:function eg(a,b){this.a=a
this.$ti=b},
hl:function hl(a,b,c){var _=this
_.a=a
_.b=b
_.c=null
_.$ti=c},
hy:function hy(){},
dE:function dE(){},
bD:function bD(a,b){this.a=a
this.$ti=b},
dA:function dA(a,b){var _=this
_.a=a
_.d=_.c=_.b=0
_.$ti=b},
hk:function hk(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=null
_.$ti=e},
bh:function bh(){},
eo:function eo(){},
eB:function eB(){},
rf(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.Q(r)
q=A.W(String(s),null,null)
throw A.a(q)}q=A.mG(p)
return q},
mG(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.hi(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.mG(a[s])
return a},
vN(a,b,c){var s,r,q,p,o=c-b
if(o<=4096)s=$.t9()
else s=new Uint8Array(o)
for(r=J.at(a),q=0;q<o;++q){p=r.h(a,b+q)
if((p&255)!==p)p=255
s[q]=p}return s},
vM(a,b,c,d){var s=a?$.t8():$.t7()
if(s==null)return null
if(0===c&&d===b.length)return A.qS(s,b)
return A.qS(s,b.subarray(c,d))},
qS(a,b){var s,r
try{s=a.decode(b)
return s}catch(r){}return null},
pG(a,b,c,d,e,f){if(B.b.a7(f,4)!==0)throw A.a(A.W("Invalid base64 padding, padded length must be multiple of four, is "+f,a,c))
if(d+e!==f)throw A.a(A.W("Invalid base64 padding, '=' not at the end",a,b))
if(e>2)throw A.a(A.W("Invalid base64 padding, more than two '=' characters",a,b))},
v7(a,b,c,d,e,f,g,h){var s,r,q,p,o,n,m=h>>>2,l=3-(h&3)
for(s=f.$flags|0,r=c,q=0;r<d;++r){p=b[r]
q=(q|p)>>>0
m=(m<<8|p)&16777215;--l
if(l===0){o=g+1
s&2&&A.a1(f)
f[g]=a.charCodeAt(m>>>18&63)
g=o+1
f[o]=a.charCodeAt(m>>>12&63)
o=g+1
f[g]=a.charCodeAt(m>>>6&63)
g=o+1
f[o]=a.charCodeAt(m&63)
m=0
l=3}}if(q>=0&&q<=255){if(e&&l<3){o=g+1
n=o+1
if(3-l===1){s&2&&A.a1(f)
f[g]=a.charCodeAt(m>>>2&63)
f[o]=a.charCodeAt(m<<4&63)
f[n]=61
f[n+1]=61}else{s&2&&A.a1(f)
f[g]=a.charCodeAt(m>>>10&63)
f[o]=a.charCodeAt(m>>>4&63)
f[n]=a.charCodeAt(m<<2&63)
f[n+1]=61}return 0}return(m<<2|3-l)>>>0}for(r=c;r<d;){p=b[r]
if(p<0||p>255)break;++r}throw A.a(A.cq(b,"Not a byte value at index "+r+": 0x"+B.b.c8(b[r],16),null))},
q_(a,b,c){return new A.dw(a,b)},
wa(a){return a.dd()},
vc(a,b){return new A.lS(a,[],A.xb())},
vd(a,b,c){var s,r=new A.a_("")
A.qx(a,r,b,c)
s=r.a
return s.charCodeAt(0)==0?s:s},
qx(a,b,c,d){var s=A.vc(b,c)
s.cb(a)},
qT(a){switch(a){case 65:return"Missing extension byte"
case 67:return"Unexpected extension byte"
case 69:return"Invalid UTF-8 byte"
case 71:return"Overlong encoding"
case 73:return"Out of unicode range"
case 75:return"Encoded surrogate"
case 77:return"Unfinished UTF-8 octet sequence"
default:return""}},
hi:function hi(a,b){this.a=a
this.b=b
this.c=null},
lR:function lR(a){this.a=a},
hj:function hj(a){this.a=a},
ef:function ef(a,b,c){this.b=a
this.c=b
this.a=c},
mp:function mp(){},
mo:function mo(){},
ic:function ic(){},
id:function id(){},
ll:function ll(a){this.a=0
this.b=a},
lm:function lm(){},
mn:function mn(a,b){this.a=a
this.b=b},
is:function is(){},
lt:function lt(a){this.a=a},
eZ:function eZ(){},
hr:function hr(a,b,c){this.a=a
this.b=b
this.$ti=c},
f1:function f1(){},
df:function df(){},
hf:function hf(a,b){this.a=a
this.b=b},
j7:function j7(){},
dw:function dw(a,b){this.a=a
this.b=b},
fw:function fw(a,b){this.a=a
this.b=b},
jG:function jG(){},
jI:function jI(a){this.b=a},
lQ:function lQ(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=!1},
jH:function jH(a){this.a=a},
lT:function lT(){},
lU:function lU(a,b){this.a=a
this.b=b},
lS:function lS(a,b,c){this.c=a
this.a=b
this.b=c},
fV:function fV(){},
lw:function lw(a,b){this.a=a
this.b=b},
me:function me(a,b){this.a=a
this.b=b},
es:function es(){},
hB:function hB(a,b,c){this.a=a
this.b=b
this.c=c},
l7:function l7(){},
l9:function l9(){},
hA:function hA(a){this.b=this.a=0
this.c=a},
mq:function mq(a,b){var _=this
_.d=a
_.b=_.a=0
_.c=b},
l8:function l8(a){this.a=a},
eE:function eE(a){this.a=a
this.b=16
this.c=0},
hD:function hD(){},
co(a){var s=A.fO(a,null)
if(s!=null)return s
throw A.a(A.W(a,null,null))},
u6(a,b){a=A.X(a,new Error())
a.stack=b.j(0)
throw a},
c6(a,b,c,d){var s,r=c?J.ug(a,d):J.pX(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
uu(a,b,c){var s,r=A.c([],c.i("o<0>"))
for(s=J.ah(a);s.m();)r.push(s.gn())
r.$flags=1
return r},
aQ(a,b){var s,r
if(Array.isArray(a))return A.c(a.slice(0),b.i("o<0>"))
s=A.c([],b.i("o<0>"))
for(r=J.ah(a);r.m();)s.push(r.gn())
return s},
oH(a,b){var s=A.uu(a,!1,b)
s.$flags=3
return s},
qg(a,b,c){var s,r,q,p,o
A.aF(b,"start")
s=c==null
r=!s
if(r){q=c-b
if(q<0)throw A.a(A.a5(c,b,null,"end",null))
if(q===0)return""}if(Array.isArray(a)){p=a
o=p.length
if(s)c=o
return A.qa(b>0||c<o?p.slice(b,c):p)}if(t.bm.b(a))return A.uV(a,b,c)
if(r)a=J.tF(a,c)
if(b>0)a=J.hS(a,b)
s=A.aQ(a,t.S)
return A.qa(s)},
uU(a){return A.al(a)},
uV(a,b,c){var s=a.length
if(b>=s)return""
return A.uI(a,b,c==null||c>s?s:c)},
fR(a,b){return new A.fu(a,A.pZ(a,!1,!0,!1,b,""))},
qf(a,b,c){var s=J.ah(b)
if(!s.m())return a
if(c.length===0){do a+=A.d(s.gn())
while(s.m())}else{a+=A.d(s.gn())
while(s.m())a=a+c+A.d(s.gn())}return a},
qt(){var s,r,q=A.uD()
if(q==null)throw A.a(A.V("'Uri.base' is not supported"))
s=$.qs
if(s!=null&&q===$.qr)return s
r=A.oS(q)
$.qs=r
$.qr=q
return r},
qR(a,b,c,d){var s,r,q,p,o,n="0123456789ABCDEF"
if(c===B.l){s=$.t6()
s=s.b.test(b)}else s=!1
if(s)return b
r=B.C.aV(b)
for(s=r.length,q=0,p="";q<s;++q){o=r[q]
if(o<128&&(u.f.charCodeAt(o)&a)!==0)p+=A.al(o)
else p=d&&o===32?p+"+":p+"%"+n[o>>>4&15]+n[o&15]}return p.charCodeAt(0)==0?p:p},
uT(){return A.aM(new Error())},
tW(a,b,c,d,e,f,g,h,i){var s=A.uJ(a,b,c,d,e,f,g,h,i)
if(s==null)return null
return new A.O(A.dg(s,h,i),h,i)},
ox(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=$.rO().eX(a)
if(c!=null){s=new A.iP()
r=c.b
q=r[1]
q.toString
p=A.co(q)
q=r[2]
q.toString
o=A.co(q)
q=r[3]
q.toString
n=A.co(q)
m=s.$1(r[4])
l=s.$1(r[5])
k=s.$1(r[6])
j=new A.iQ().$1(r[7])
i=B.b.V(j,1000)
h=r[8]!=null
if(h){g=r[9]
if(g!=null){f=g==="-"?-1:1
q=r[10]
q.toString
e=A.co(q)
l-=f*(s.$1(r[11])+60*e)}}d=A.tW(p,o,n,m,l,k,i,j%1000,h)
if(d==null)throw A.a(A.W("Time out of range",a,null))
return d}else throw A.a(A.W("Invalid date format",a,null))},
tY(a){var s,r
try{s=A.ox(a)
return s}catch(r){if(A.Q(r) instanceof A.b_)return null
else throw r}},
dg(a,b,c){var s="microsecond"
if(b<0||b>999)throw A.a(A.a5(b,0,999,s,null))
if(a<-864e13||a>864e13)throw A.a(A.a5(a,-864e13,864e13,"millisecondsSinceEpoch",null))
if(a===864e13&&b!==0)throw A.a(A.cq(b,s,"Time including microseconds is outside valid range"))
A.eL(c,"isUtc",t.y)
return a},
pO(a){var s=Math.abs(a),r=a<0?"-":""
if(s>=1000)return""+a
if(s>=100)return r+"0"+s
if(s>=10)return r+"00"+s
return r+"000"+s},
tX(a){var s=Math.abs(a),r=a<0?"-":"+"
if(s>=1e5)return r+s
return r+"0"+s},
iO(a){if(a>=100)return""+a
if(a>=10)return"0"+a
return"00"+a},
b9(a){if(a>=10)return""+a
return"0"+a},
fb(a,b){return new A.aD(a+1000*b)},
u5(a,b){var s,r
for(s=0;s<4;++s){r=a[s]
if(r.b===b)return r}throw A.a(A.cq(b,"name","No enum value with that name"))},
fh(a){if(typeof a=="number"||A.hI(a)||a==null)return J.A(a)
if(typeof a=="string")return JSON.stringify(a)
return A.q9(a)},
u7(a,b){A.eL(a,"error",t.K)
A.eL(b,"stackTrace",t.gm)
A.u6(a,b)},
bP(a){return new A.eT(a)},
aw(a,b){return new A.aP(!1,null,b,a)},
cq(a,b,c){return new A.aP(!0,a,b,c)},
i7(a,b){return a},
uK(a){var s=null
return new A.cK(s,s,!1,s,s,a)},
uL(a,b){return new A.cK(null,null,!0,a,b,"Value not in range")},
a5(a,b,c,d,e){return new A.cK(b,c,!0,a,d,"Invalid value")},
bg(a,b,c){if(0>a||a>c)throw A.a(A.a5(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.a(A.a5(b,a,c,"end",null))
return b}return c},
aF(a,b){if(a<0)throw A.a(A.a5(a,0,null,b,null))
return a},
fq(a,b,c,d,e){return new A.fp(b,!0,a,e,"Index out of range")},
V(a){return new A.dX(a)},
qp(a){return new A.fW(a)},
az(a){return new A.bk(a)},
T(a){return new A.f5(a)},
a8(a){return new A.ec(a)},
W(a,b,c){return new A.b_(a,b,c)},
uf(a,b,c){var s,r
if(A.pf(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.c([],t.s)
$.cn.push(a)
try{A.wC(a,s)}finally{$.cn.pop()}r=A.qf(b,s,", ")+c
return r.charCodeAt(0)==0?r:r},
fr(a,b,c){var s,r
if(A.pf(a))return b+"..."+c
s=new A.a_(b)
$.cn.push(a)
try{r=s
r.a=A.qf(r.a,a,", ")}finally{$.cn.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
wC(a,b){var s,r,q,p,o,n,m,l=a.gq(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.m())return
s=A.d(l.gn())
b.push(s)
k+=s.length+2;++j}if(!l.m()){if(j<=5)return
r=b.pop()
q=b.pop()}else{p=l.gn();++j
if(!l.m()){if(j<=4){b.push(A.d(p))
return}r=A.d(p)
q=b.pop()
k+=r.length+2}else{o=l.gn();++j
for(;l.m();p=o,o=n){n=l.gn();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
k-=b.pop().length+2;--j}b.push("...")
return}}q=A.d(p)
r=A.d(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)b.push(m)
b.push(q)
b.push(r)},
q3(a,b,c,d,e){return new A.bT(a,b.i("@<0>").G(c).G(d).G(e).i("bT<1,2,3,4>"))},
bx(a,b,c,d){var s
if(B.i===c){s=J.av(a)
b=J.av(b)
return A.kP(A.bl(A.bl($.hO(),s),b))}if(B.i===d){s=J.av(a)
b=J.av(b)
c=J.av(c)
return A.kP(A.bl(A.bl(A.bl($.hO(),s),b),c))}s=J.av(a)
b=J.av(b)
c=J.av(c)
d=J.av(d)
d=A.kP(A.bl(A.bl(A.bl(A.bl($.hO(),s),b),c),d))
return d},
uB(a){var s,r,q=$.hO()
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.M)(a),++r)q=A.bl(q,J.av(a[r]))
return A.kP(q)},
nF(a){A.xP(a)},
oS(a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=null,a4=a5.length
if(a4>=5){s=((a5.charCodeAt(4)^58)*3|a5.charCodeAt(0)^100|a5.charCodeAt(1)^97|a5.charCodeAt(2)^116|a5.charCodeAt(3)^97)>>>0
if(s===0)return A.qq(a4<a4?B.a.p(a5,0,a4):a5,5,a3).gfv()
else if(s===32)return A.qq(B.a.p(a5,5,a4),0,a3).gfv()}r=A.c6(8,0,!1,t.S)
r[0]=0
r[1]=-1
r[2]=-1
r[7]=-1
r[3]=0
r[4]=0
r[5]=a4
r[6]=a4
if(A.rn(a5,0,a4,0,r)>=14)r[7]=a4
q=r[1]
if(q>=0)if(A.rn(a5,0,q,20,r)===20)r[7]=q
p=r[2]+1
o=r[3]
n=r[4]
m=r[5]
l=r[6]
if(l<m)m=l
if(n<p)n=m
else if(n<=q)n=q+1
if(o<p)o=n
k=r[7]<0
j=a3
if(k){k=!1
if(!(p>q+3)){i=o>0
if(!(i&&o+1===n)){if(!B.a.P(a5,"\\",n))if(p>0)h=B.a.P(a5,"\\",p-1)||B.a.P(a5,"\\",p-2)
else h=!1
else h=!0
if(!h){if(!(m<a4&&m===n+2&&B.a.P(a5,"..",n)))h=m>n+2&&B.a.P(a5,"/..",m-3)
else h=!0
if(!h)if(q===4){if(B.a.P(a5,"file",0)){if(p<=0){if(!B.a.P(a5,"/",n)){g="file:///"
s=3}else{g="file://"
s=2}a5=g+B.a.p(a5,n,a4)
m+=s
l+=s
a4=a5.length
p=7
o=7
n=7}else if(n===m){++l
f=m+1
a5=B.a.b2(a5,n,m,"/");++a4
m=f}j="file"}else if(B.a.P(a5,"http",0)){if(i&&o+3===n&&B.a.P(a5,"80",o+1)){l-=3
e=n-3
m-=3
a5=B.a.b2(a5,o,n,"")
a4-=3
n=e}j="http"}}else if(q===5&&B.a.P(a5,"https",0)){if(i&&o+4===n&&B.a.P(a5,"443",o+1)){l-=4
e=n-4
m-=4
a5=B.a.b2(a5,o,n,"")
a4-=3
n=e}j="https"}k=!h}}}}if(k)return new A.hs(a4<a5.length?B.a.p(a5,0,a4):a5,q,p,o,n,m,l,j)
if(j==null)if(q>0)j=A.vG(a5,0,q)
else{if(q===0)A.cZ(a5,0,"Invalid empty scheme")
j=""}d=a3
if(p>0){c=q+3
b=c<p?A.vH(a5,c,p-1):""
a=A.vC(a5,p,o,!1)
i=o+1
if(i<n){a0=A.fO(B.a.p(a5,i,n),a3)
d=A.vE(a0==null?A.ao(A.W("Invalid port",a5,i)):a0,j)}}else{a=a3
b=""}a1=A.vD(a5,n,m,a3,j,a!=null)
a2=m<l?A.vF(a5,m+1,l,a3):a3
return A.vx(j,b,a,d,a1,a2,l<a4?A.vB(a5,l+1,a4):a3)},
v2(a){return A.mm(a,0,a.length,B.l,!1)},
qv(a){var s=t.N
return B.c.kb(A.c(a.split("&"),t.s),A.i(s,s),new A.l6(B.l))},
h_(a,b,c){throw A.a(A.W("Illegal IPv4 address, "+a,b,c))},
v_(a,b,c,d,e){var s,r,q,p,o,n,m,l,k="invalid character"
for(s=d.$flags|0,r=b,q=r,p=0,o=0;;){n=q>=c?0:a.charCodeAt(q)
m=n^48
if(m<=9){if(o!==0||q===r){o=o*10+m
if(o<=255){++q
continue}A.h_("each part must be in the range 0..255",a,r)}A.h_("parts must not have leading zeros",a,r)}if(q===r){if(q===c)break
A.h_(k,a,q)}l=p+1
s&2&&A.a1(d)
d[e+p]=o
if(n===46){if(l<4){++q
p=l
r=q
o=0
continue}break}if(q===c){if(l===4)return
break}A.h_(k,a,q)
p=l}A.h_("IPv4 address should contain exactly 4 parts",a,q)},
v0(a,b,c){var s
if(b===c)throw A.a(A.W("Empty IP address",a,b))
if(a.charCodeAt(b)===118){s=A.v1(a,b,c)
if(s!=null)throw A.a(s)
return!1}A.qu(a,b,c)
return!0},
v1(a,b,c){var s,r,q,p,o="Missing hex-digit in IPvFuture address";++b
for(s=b;;s=r){if(s<c){r=s+1
q=a.charCodeAt(s)
if((q^48)<=9)continue
p=q|32
if(p>=97&&p<=102)continue
if(q===46){if(r-1===b)return new A.b_(o,a,r)
s=r
break}return new A.b_("Unexpected character",a,r-1)}if(s-1===b)return new A.b_(o,a,s)
return new A.b_("Missing '.' in IPvFuture address",a,s)}if(s===c)return new A.b_("Missing address in IPvFuture address, host, cursor",null,null)
for(;;){if((u.f.charCodeAt(a.charCodeAt(s))&16)!==0){++s
if(s<c)continue
return null}return new A.b_("Invalid IPvFuture address character",a,s)}},
qu(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a="an address must contain at most 8 parts",a0=new A.l5(a1)
if(a3-a2<2)a0.$2("address is too short",null)
s=new Uint8Array(16)
r=-1
q=0
if(a1.charCodeAt(a2)===58)if(a1.charCodeAt(a2+1)===58){p=a2+2
o=p
r=0
q=1}else{a0.$2("invalid start colon",a2)
p=a2
o=p}else{p=a2
o=p}for(n=0,m=!0;;){l=p>=a3?0:a1.charCodeAt(p)
A:{k=l^48
j=!1
if(k<=9)i=k
else{h=l|32
if(h>=97&&h<=102)i=h-87
else break A
m=j}if(p<o+4){n=n*16+i;++p
continue}a0.$2("an IPv6 part can contain a maximum of 4 hex digits",o)}if(p>o){if(l===46){if(m){if(q<=6){A.v_(a1,o,a3,s,q*2)
q+=2
p=a3
break}a0.$2(a,o)}break}g=q*2
s[g]=B.b.bK(n,8)
s[g+1]=n&255;++q
if(l===58){if(q<8){++p
o=p
n=0
m=!0
continue}a0.$2(a,p)}break}if(l===58){if(r<0){f=q+1;++p
r=q
q=f
o=p
continue}a0.$2("only one wildcard `::` is allowed",p)}if(r!==q-1)a0.$2("missing part",p)
break}if(p<a3)a0.$2("invalid character",p)
if(q<8){if(r<0)a0.$2("an address without a wildcard must contain exactly 8 parts",a3)
e=r+1
d=q-e
if(d>0){c=e*2
b=16-d*2
B.k.U(s,b,16,s,c)
B.k.k7(s,c,b,0)}}return s},
vx(a,b,c,d,e,f,g){return new A.eC(a,b,c,d,e,f,g)},
qL(a){if(a==="http")return 80
if(a==="https")return 443
return 0},
cZ(a,b,c){throw A.a(A.W(c,a,b))},
vE(a,b){var s=A.qL(b)
if(a===s)return null
return a},
vC(a,b,c,d){var s,r,q,p,o,n,m,l
if(b===c)return""
if(a.charCodeAt(b)===91){s=c-1
if(a.charCodeAt(s)!==93)A.cZ(a,b,"Missing end `]` to match `[` in host")
r=b+1
q=""
if(a.charCodeAt(r)!==118){p=A.vz(a,r,s)
if(p<s){o=p+1
q=A.qQ(a,B.a.P(a,"25",o)?p+3:o,s,"%25")}s=p}n=A.v0(a,r,s)
m=B.a.p(a,r,s)
return"["+(n?m.toLowerCase():m)+q+"]"}for(l=b;l<c;++l)if(a.charCodeAt(l)===58){s=B.a.aW(a,"%",b)
s=s>=b&&s<c?s:c
if(s<c){o=s+1
q=A.qQ(a,B.a.P(a,"25",o)?s+3:o,c,"%25")}else q=""
A.qu(a,b,s)
return"["+B.a.p(a,b,s)+q+"]"}return A.vJ(a,b,c)},
vz(a,b,c){var s=B.a.aW(a,"%",b)
return s>=b&&s<c?s:c},
qQ(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=d!==""?new A.a_(d):null
for(s=b,r=s,q=!0;s<c;){p=a.charCodeAt(s)
if(p===37){o=A.p0(a,s,!0)
n=o==null
if(n&&q){s+=3
continue}if(i==null)i=new A.a_("")
m=i.a+=B.a.p(a,r,s)
if(n)o=B.a.p(a,s,s+3)
else if(o==="%")A.cZ(a,s,"ZoneID should not contain % anymore")
i.a=m+o
s+=3
r=s
q=!0}else if(p<127&&(u.f.charCodeAt(p)&1)!==0){if(q&&65<=p&&90>=p){if(i==null)i=new A.a_("")
if(r<s){i.a+=B.a.p(a,r,s)
r=s}q=!1}++s}else{l=1
if((p&64512)===55296&&s+1<c){k=a.charCodeAt(s+1)
if((k&64512)===56320){p=65536+((p&1023)<<10)+(k&1023)
l=2}}j=B.a.p(a,r,s)
if(i==null){i=new A.a_("")
n=i}else n=i
n.a+=j
m=A.p_(p)
n.a+=m
s+=l
r=s}}if(i==null)return B.a.p(a,b,c)
if(r<c){j=B.a.p(a,r,c)
i.a+=j}n=i.a
return n.charCodeAt(0)==0?n:n},
vJ(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=u.f
for(s=b,r=s,q=null,p=!0;s<c;){o=a.charCodeAt(s)
if(o===37){n=A.p0(a,s,!0)
m=n==null
if(m&&p){s+=3
continue}if(q==null)q=new A.a_("")
l=B.a.p(a,r,s)
if(!p)l=l.toLowerCase()
k=q.a+=l
j=3
if(m)n=B.a.p(a,s,s+3)
else if(n==="%"){n="%25"
j=1}q.a=k+n
s+=j
r=s
p=!0}else if(o<127&&(h.charCodeAt(o)&32)!==0){if(p&&65<=o&&90>=o){if(q==null)q=new A.a_("")
if(r<s){q.a+=B.a.p(a,r,s)
r=s}p=!1}++s}else if(o<=93&&(h.charCodeAt(o)&1024)!==0)A.cZ(a,s,"Invalid character")
else{j=1
if((o&64512)===55296&&s+1<c){i=a.charCodeAt(s+1)
if((i&64512)===56320){o=65536+((o&1023)<<10)+(i&1023)
j=2}}l=B.a.p(a,r,s)
if(!p)l=l.toLowerCase()
if(q==null){q=new A.a_("")
m=q}else m=q
m.a+=l
k=A.p_(o)
m.a+=k
s+=j
r=s}}if(q==null)return B.a.p(a,b,c)
if(r<c){l=B.a.p(a,r,c)
if(!p)l=l.toLowerCase()
q.a+=l}m=q.a
return m.charCodeAt(0)==0?m:m},
vG(a,b,c){var s,r,q
if(b===c)return""
if(!A.qN(a.charCodeAt(b)))A.cZ(a,b,"Scheme not starting with alphabetic character")
for(s=b,r=!1;s<c;++s){q=a.charCodeAt(s)
if(!(q<128&&(u.f.charCodeAt(q)&8)!==0))A.cZ(a,s,"Illegal scheme character")
if(65<=q&&q<=90)r=!0}a=B.a.p(a,b,c)
return A.vy(r?a.toLowerCase():a)},
vy(a){if(a==="http")return"http"
if(a==="file")return"file"
if(a==="https")return"https"
if(a==="package")return"package"
return a},
vH(a,b,c){return A.eD(a,b,c,16,!1,!1)},
vD(a,b,c,d,e,f){var s=e==="file",r=s||f,q=A.eD(a,b,c,128,!0,!0)
if(q.length===0){if(s)return"/"}else if(r&&!B.a.E(q,"/"))q="/"+q
return A.vI(q,e,f)},
vI(a,b,c){var s=b.length===0
if(s&&!c&&!B.a.E(a,"/")&&!B.a.E(a,"\\"))return A.vK(a,!s||c)
return A.vL(a)},
vF(a,b,c,d){return A.eD(a,b,c,256,!0,!1)},
vB(a,b,c){return A.eD(a,b,c,256,!0,!1)},
p0(a,b,c){var s,r,q,p,o,n=b+2
if(n>=a.length)return"%"
s=a.charCodeAt(b+1)
r=a.charCodeAt(n)
q=A.nq(s)
p=A.nq(r)
if(q<0||p<0)return"%"
o=q*16+p
if(o<127&&(u.f.charCodeAt(o)&1)!==0)return A.al(c&&65<=o&&90>=o?(o|32)>>>0:o)
if(s>=97||r>=97)return B.a.p(a,b,b+3).toUpperCase()
return null},
p_(a){var s,r,q,p,o,n="0123456789ABCDEF"
if(a<=127){s=new Uint8Array(3)
s[0]=37
s[1]=n.charCodeAt(a>>>4)
s[2]=n.charCodeAt(a&15)}else{if(a>2047)if(a>65535){r=240
q=4}else{r=224
q=3}else{r=192
q=2}s=new Uint8Array(3*q)
for(p=0;--q,q>=0;r=128){o=B.b.j3(a,6*q)&63|r
s[p]=37
s[p+1]=n.charCodeAt(o>>>4)
s[p+2]=n.charCodeAt(o&15)
p+=3}}return A.qg(s,0,null)},
eD(a,b,c,d,e,f){var s=A.qP(a,b,c,d,e,f)
return s==null?B.a.p(a,b,c):s},
qP(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=null,i=u.f
for(s=!e,r=b,q=r,p=j;r<c;){o=a.charCodeAt(r)
if(o<127&&(i.charCodeAt(o)&d)!==0)++r
else{n=1
if(o===37){m=A.p0(a,r,!1)
if(m==null){r+=3
continue}if("%"===m)m="%25"
else n=3}else if(o===92&&f)m="/"
else if(s&&o<=93&&(i.charCodeAt(o)&1024)!==0){A.cZ(a,r,"Invalid character")
n=j
m=n}else{if((o&64512)===55296){l=r+1
if(l<c){k=a.charCodeAt(l)
if((k&64512)===56320){o=65536+((o&1023)<<10)+(k&1023)
n=2}}}m=A.p_(o)}if(p==null){p=new A.a_("")
l=p}else l=p
l.a=(l.a+=B.a.p(a,q,r))+m
r+=n
q=r}}if(p==null)return j
if(q<c){s=B.a.p(a,q,c)
p.a+=s}s=p.a
return s.charCodeAt(0)==0?s:s},
qO(a){if(B.a.E(a,"."))return!0
return B.a.bY(a,"/.")!==-1},
vL(a){var s,r,q,p,o,n
if(!A.qO(a))return a
s=A.c([],t.s)
for(r=a.split("/"),q=r.length,p=!1,o=0;o<q;++o){n=r[o]
if(n===".."){if(s.length!==0){s.pop()
if(s.length===0)s.push("")}p=!0}else{p="."===n
if(!p)s.push(n)}}if(p)s.push("")
return B.c.ag(s,"/")},
vK(a,b){var s,r,q,p,o,n
if(!A.qO(a))return!b?A.qM(a):a
s=A.c([],t.s)
for(r=a.split("/"),q=r.length,p=!1,o=0;o<q;++o){n=r[o]
if(".."===n){if(s.length!==0&&B.c.gd5(s)!=="..")s.pop()
else s.push("..")
p=!0}else{p="."===n
if(!p)s.push(n.length===0&&s.length===0?"./":n)}}if(s.length===0)return"./"
if(p)s.push("")
if(!b)s[0]=A.qM(s[0])
return B.c.ag(s,"/")},
qM(a){var s,r,q=a.length
if(q>=2&&A.qN(a.charCodeAt(0)))for(s=1;s<q;++s){r=a.charCodeAt(s)
if(r===58)return B.a.p(a,0,s)+"%3A"+B.a.R(a,s+1)
if(r>127||(u.f.charCodeAt(r)&8)===0)break}return a},
vA(a,b){var s,r,q
for(s=0,r=0;r<2;++r){q=a.charCodeAt(b+r)
if(48<=q&&q<=57)s=s*16+q-48
else{q|=32
if(97<=q&&q<=102)s=s*16+q-87
else throw A.a(A.aw("Invalid URL encoding",null))}}return s},
mm(a,b,c,d,e){var s,r,q,p,o=b
for(;;){if(!(o<c)){s=!0
break}r=a.charCodeAt(o)
q=!0
if(r<=127)if(r!==37)q=e&&r===43
if(q){s=!1
break}++o}if(s)if(B.l===d)return B.a.p(a,b,c)
else p=new A.bV(B.a.p(a,b,c))
else{p=A.c([],t.t)
for(q=a.length,o=b;o<c;++o){r=a.charCodeAt(o)
if(r>127)throw A.a(A.aw("Illegal percent encoding in URI",null))
if(r===37){if(o+3>q)throw A.a(A.aw("Truncated URI",null))
p.push(A.vA(a,o+1))
o+=2}else if(e&&r===43)p.push(32)
else p.push(r)}}return d.aG(p)},
qN(a){var s=a|32
return 97<=s&&s<=122},
qq(a,b,c){var s,r,q,p,o,n,m,l,k="Invalid MIME type",j=A.c([b-1],t.t)
for(s=a.length,r=b,q=-1,p=null;r<s;++r){p=a.charCodeAt(r)
if(p===44||p===59)break
if(p===47){if(q<0){q=r
continue}throw A.a(A.W(k,a,r))}}if(q<0&&r>b)throw A.a(A.W(k,a,r))
while(p!==44){j.push(r);++r
for(o=-1;r<s;++r){p=a.charCodeAt(r)
if(p===61){if(o<0)o=r}else if(p===59||p===44)break}if(o>=0)j.push(o)
else{n=B.c.gd5(j)
if(p!==44||r!==n+7||!B.a.P(a,"base64",n+1))throw A.a(A.W("Expecting '='",a,r))
break}}j.push(r)
m=r+1
if((j.length&1)===1)a=B.ak.kt(a,m,s)
else{l=A.qP(a,m,s,256,!0,!1)
if(l!=null)a=B.a.b2(a,m,s,l)}return new A.l4(a,j,c)},
rn(a,b,c,d,e){var s,r,q
for(s=b;s<c;++s){r=a.charCodeAt(s)^96
if(r>95)r=31
q='\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe3\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x0e\x03\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xea\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\n\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xeb\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\xeb\xeb\xeb\x8b\xeb\xeb\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\xeb\x83\xeb\xeb\x8b\xeb\x8b\xeb\xcd\x8b\xeb\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x92\x83\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\xeb\x8b\xeb\x8b\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xebD\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x12D\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\xe5\xe5\xe5\x05\xe5D\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe8\x8a\xe5\xe5\x05\xe5\x05\xe5\xcd\x05\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x8a\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05f\x05\xe5\x05\xe5\xac\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\xe5\xe5\xe5\x05\xe5D\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\x8a\xe5\xe5\x05\xe5\x05\xe5\xcd\x05\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x8a\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05f\x05\xe5\x05\xe5\xac\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7D\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\xe7\xe7\xe7\xe7\xe7\xe7\xcd\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\xe7\x07\x07\x07\x07\x07\x07\x07\x07\x07\xe7\xe7\xe7\xe7\xe7\xac\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7D\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\xe7\xe7\xe7\xe7\xe7\xe7\xcd\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\x07\x07\x07\x07\x07\x07\x07\x07\x07\x07\xe7\xe7\xe7\xe7\xe7\xac\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\x05\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x10\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x12\n\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\v\n\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xec\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\xec\xec\xec\f\xec\xec\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\xec\xec\xec\xec\f\xec\f\xec\xcd\f\xec\f\f\f\f\f\f\f\f\f\xec\f\f\f\f\f\f\f\f\f\f\xec\f\xec\f\xec\f\xed\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\xed\xed\xed\r\xed\xed\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\xed\xed\xed\xed\r\xed\r\xed\xed\r\xed\r\r\r\r\r\r\r\r\r\xed\r\r\r\r\r\r\r\r\r\r\xed\r\xed\r\xed\r\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xea\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x0f\xea\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe9\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\t\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x11\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xe9\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\v\t\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x13\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\v\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xf5\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\x15\xf5\x15\x15\xf5\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\xf5\xf5\xf5\xf5\xf5\xf5'.charCodeAt(d*96+r)
d=q&31
e[q>>>5]=s}return d},
O:function O(a,b,c){this.a=a
this.b=b
this.c=c},
iP:function iP(){},
iQ:function iQ(){},
aD:function aD(a){this.a=a},
lz:function lz(){},
H:function H(){},
eT:function eT(a){this.a=a},
bm:function bm(){},
aP:function aP(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
cK:function cK(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
fp:function fp(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
dX:function dX(a){this.a=a},
fW:function fW(a){this.a=a},
bk:function bk(a){this.a=a},
f5:function f5(a){this.a=a},
fK:function fK(){},
dR:function dR(){},
ec:function ec(a){this.a=a},
b_:function b_(a,b,c){this.a=a
this.b=b
this.c=c},
f:function f(){},
R:function R(a,b,c){this.a=a
this.b=b
this.$ti=c},
E:function E(){},
m:function m(){},
hw:function hw(){},
a_:function a_(a){this.a=a},
l6:function l6(a){this.a=a},
l5:function l5(a){this.a=a},
eC:function eC(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.z=_.y=_.x=_.w=$},
l4:function l4(a,b,c){this.a=a
this.b=b
this.c=c},
hs:function hs(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=null},
h9:function h9(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.z=_.y=_.x=_.w=$},
bz:function bz(){},
c1(a,b){var s,r,q,p,o
if(b.length===0)return!1
s=b.split(".")
r=v.G
for(q=s.length,p=0;p<q;++p,r=o){o=r[s[p]]
A.qX(o)
if(o==null)return!1}return a instanceof t.L.a(r)},
kg:function kg(a){this.a=a},
aK(a){var s
if(typeof a=="function")throw A.a(A.aw("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d){return b(c,d,arguments.length)}}(A.qY,a)
s[$.eP()]=a
return s},
p3(a){var s
if(typeof a=="function")throw A.a(A.aw("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d,e){return b(c,d,e,arguments.length)}}(A.w2,a)
s[$.eP()]=a
return s},
w1(a){return a.$0()},
qY(a,b,c){if(c>=1)return a.$1(b)
return a.$0()},
w2(a,b,c,d){if(d>=2)return a.$2(b,c)
if(d===1)return a.$1(b)
return a.$0()},
re(a){return a==null||A.hI(a)||typeof a=="number"||typeof a=="string"||t.gj.b(a)||t.gc.b(a)||t.go.b(a)||t.dQ.b(a)||t.h7.b(a)||t.an.b(a)||t.bv.b(a)||t.h4.b(a)||t.gN.b(a)||t.A.b(a)||t.fd.b(a)},
a0(a){if(A.re(a))return a
return new A.ny(new A.ee(t.hg)).$1(a)},
b4(a,b){return a[b]},
w3(a,b,c,d){return a[b](c,d)},
x6(a,b){var s,r
if(b==null)return new a()
if(b instanceof Array)switch(b.length){case 0:return new a()
case 1:return new a(b[0])
case 2:return new a(b[0],b[1])
case 3:return new a(b[0],b[1],b[2])
case 4:return new a(b[0],b[1],b[2],b[3])}s=[null]
B.c.aR(s,b)
r=a.bind.apply(a,s)
String(r)
return new r()},
d6(a,b){var s=new A.C($.x,b.i("C<0>")),r=new A.aA(s,b.i("aA<0>"))
a.then(A.d4(new A.nG(r),1),A.d4(new A.nH(r),1))
return s},
ny:function ny(a){this.a=a},
nG:function nG(a){this.a=a},
nH:function nH(a){this.a=a},
lO:function lO(){},
fe:function fe(){},
uR(a,b){return new A.bi(a,b)},
q4(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1){return new A.cb(b1,l,m)},
ht:function ht(a,b,c){this.a=a
this.b=b
this.c=c},
ce:function ce(a,b){this.a=a
this.c=b},
iB:function iB(a){this.a=a},
iC:function iC(){},
fI:function fI(){},
cH:function cH(a,b){this.a=a
this.b=b},
bi:function bi(a,b){this.a=a
this.b=b},
dx:function dx(a,b){this.a=a
this.b=b},
jK:function jK(a,b){this.a=a
this.b=b},
aq:function aq(a,b,c,d,e){var _=this
_.b=a
_.d=b
_.e=c
_.f=d
_.r=e},
jJ:function jJ(){},
kl:function kl(){},
b7:function b7(a,b){this.a=a
this.b=b},
cC:function cC(a,b,c){this.a=a
this.b=b
this.c=c},
cP:function cP(a,b,c){this.a=a
this.b=b
this.c=c},
h1:function h1(a,b){this.a=a
this.b=b},
dY:function dY(a,b){this.a=a
this.b=b},
bf:function bf(a,b){this.a=a
this.b=b},
by:function by(a,b){this.a=a
this.b=b},
dN:function dN(a,b){this.a=a
this.b=b},
cb:function cb(a,b,c){this.a=a
this.x=b
this.y=c},
cI:function cI(){},
iW:function iW(){},
eW:function eW(a,b){this.a=a
this.b=b},
nd(a,b){var s=0,r=A.t(t.H),q,p,o
var $async$nd=A.u(function(c,d){if(c===1)return A.p(d,r)
for(;;)switch(s){case 0:q=new A.i_(new A.ne(),new A.nf(a,b))
p=v.G._flutter
o=p==null?null:p.loader
s=o==null||!("didCreateEngineInitializer" in o)?2:4
break
case 2:s=5
return A.j(q.aT(),$async$nd)
case 5:s=3
break
case 4:o.didCreateEngineInitializer(q.kC())
case 3:return A.q(null,r)}})
return A.r($async$nd,r)},
i8:function i8(a){this.b=a},
dc:function dc(a,b){this.a=a
this.b=b},
be:function be(a,b){this.a=a
this.b=b},
ir:function ir(){this.f=this.d=this.b=$},
ne:function ne(){},
nf:function nf(a,b){this.a=a
this.b=b},
kU:function kU(){},
xx(){var s,r=A.c([],t.P),q=new A.S(r)
q.fQ(1)
s=new A.h3()
if(!B.c.t(r,s))r.push(s)
$.d8().a.l(0,A.as(t.en),q)
$.B=q
new A.j1().aY().bQ(new A.nC())},
nC:function nC(){},
j1:function j1(){var _=this
_.b=_.a=$
_.c="Trellis"
_.e=_.d=!1},
j2:function j2(a,b){this.a=a
this.b=b},
j3:function j3(){},
j4:function j4(a,b,c){this.a=a
this.b=b
this.c=c},
j6:function j6(a,b,c){this.a=a
this.b=b
this.c=c},
j5:function j5(a){this.a=a},
S:function S(a){this.a=1
this.b=a},
kA:function kA(a,b){this.a=a
this.b=b},
ia:function ia(a){this.a=a
this.b=null},
ib:function ib(a){this.a=a},
tH(a){var s=t.N,r=t.af
s=new A.ie(a,A.i(s,t.l),A.i(s,r),A.i(s,r),A.i(s,t.al),A.i(s,t.fE),A.i(s,t.z),A.i(t.m,s),A.dz(s),A.dz(s),B.aw)
s.h4(a,!0,!0)
return s},
ie:function ie(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.d=b
_.e=c
_.f=d
_.r=e
_.w=f
_.x=g
_.y=h
_.z=i
_.Q=j
_.at=null
_.ax=k
_.ay=null},
il:function il(a){this.a=a},
io:function io(){},
im:function im(){},
ip:function ip(){},
ii:function ii(a){this.a=a},
ik:function ik(a){this.a=a},
ij:function ij(a,b){this.a=a
this.b=b},
ih:function ih(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ig:function ig(a){this.a=a},
iq:function iq(a){this.a=a},
iS:function iS(a){this.a=a
this.b=!1},
iT:function iT(a){this.a=a},
fa:function fa(){var _=this
_.a=$
_.d=_.c=_.b=null},
kG:function kG(a){this.a=a},
cL:function cL(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kB:function kB(a,b){this.a=a
this.b=b},
k1:function k1(a,b){this.a=a
this.b=b},
dD:function dD(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
ws(a){var s
if(a.length!==0){s=new A.bV(a)
s=s.cZ(s,new A.mX())}else s=!1
return s},
wT(a){if(a==null||J.k(a,!1))return!1
if(typeof a=="string")return a.length!==0
if(t.j.b(a))return J.hR(a)
if(t.f.b(a))return a.gF(a)
if(typeof a=="number")return a!==0
return!0},
p6(a){if(a==null)return""
if(typeof a=="string")return a
return J.A(a)},
bF:function bF(a,b){this.a=a
this.b=b},
mX:function mX(){},
ck:function ck(){},
bI:function bI(a){this.a=a},
eF:function eF(a,b){this.a=a
this.b=b},
cX:function cX(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
eq:function eq(a,b){this.b=a
this.c=b},
m7:function m7(a){this.a=a},
p8(a,b){var s,r,q,p,o,n,m,l,k=J.A(a)
if(J.pC(k,"429"))return"Too many attempts \u2014 please wait a minute and try again."
s=J.tA(k,"{")
if(s>=0)try{r=t.a.a(B.e.X(J.tE(k,s),null))
n=J.a2(r,"message")
q=n==null?J.a2(r,"error"):n
if(typeof q=="string"&&q.length!==0)return q
p=J.a2(r,"errors")
if(t.f.b(p)){m=p
m=m.gF(m)}else m=!1
if(m){m=p.gad()
o=m.gT(m)
if(t.j.b(o)&&J.hR(o)&&typeof J.hQ(o)=="string"){m=A.aI(J.hQ(o))
return m}if(typeof o=="string"&&o.length!==0)return o}}catch(l){}return b},
l3:function l3(a){this.a=a},
bt:function bt(a,b,c){var _=this
_.a=a
_.e=_.d=_.c=_.b=null
_.f=0
_.r=b
_.w=c},
hZ:function hZ(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
hW:function hW(a,b,c){this.a=a
this.b=b
this.c=c},
hX:function hX(a,b){this.a=a
this.b=b},
hY:function hY(a,b){this.a=a
this.b=b},
hV:function hV(a,b){this.a=a
this.b=b},
hh:function hh(a,b){this.a=a
this.b=b},
h3:function h3(){this.a=$},
xR(a,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d="password",c=A.bN("Account","member-account"),b=c.querySelector(".trellis-member-card-body")
if(b==null)b=A.aa(b)
s=new A.nM(b)
r=v.G
q=r.document.createElement("div")
q.className="trellis-member-row"
p=r.document.createElement("span")
p.className="trellis-member-row-label"
p.textContent="Role"
o=r.document.createElement("span")
o.className="trellis-member-row-value"
o.textContent="\u2026"
q.appendChild(p)
q.appendChild(o)
q.className="trellis-member-row trellis-member-role"
b.appendChild(q)
n=s.$2("Display name","name")
m=s.$3$type("Email","email","email")
l=r.document.createElement("label")
l.className="trellis-member-field"
k=r.document.createElement("span")
k.className="trellis-member-field-label"
k.textContent="Bio"
l.appendChild(k)
j=r.document.createElement("textarea")
j.className="trellis-member-input trellis-member-bio"
j.setAttribute("data-field","bio")
l.appendChild(j)
b.appendChild(l)
i=s.$4$hint$type("New password (optional)",d,"Leave blank to keep your current password",d)
h=r.document.createElement("div")
h.className="trellis-member-actions"
b.appendChild(h)
g=r.document.createElement("button")
g.type="button"
g.className="trellis-btn"
g.textContent="Save changes"
f=r.document.createElement("span")
f.className="trellis-member-status"
h.appendChild(g)
h.appendChild(f)
e=$.aC()
b.appendChild(A.bL("profile"))
s=e.a
s===$&&A.K()
s.f.l(0,"profile",new A.nK(q,n,m,b,j))
A.ar(g,"click",new A.nL(g,f,e,n,m,i,j),!1)
return c},
nM:function nM(a){this.a=a},
nK:function nK(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
nL:function nL(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
xS(a){var s,r,q,p
if(a===B.a1)return A.wI()
else{s=v.G
r=s.document.createElement("div")
r.className="login-container"
q=s.document.createElement("div")
q.className="login-header"
p=s.document.createElement("h1")
p.textContent="Trellis Dashboard"
q.append(p)
r.append(q)
r.append(A.p1(!0))
return r}},
wI(){var s,r,q,p,o,n=v.G,m=n.document.createElement("div")
m.className="login-modal-overlay"
m.id="login-modal"
s=n.document.createElement("div")
s.className="login-modal"
r=n.document.createElement("div")
r.className="login-modal-header"
q=n.document.createElement("h2")
q.textContent="Login to Trellis"
r.append(q)
p=n.document.createElement("button")
p.className="login-modal-close"
p.textContent="\xd7"
p.setAttribute("aria-label","Close")
A.ar(p,"click",new A.n6(m),!1)
r.append(p)
s.append(r)
o=n.document.createElement("div")
o.className="login-modal-body"
o.append(A.p1(!1))
s.append(o)
m.append(s)
A.ar(m,"click",new A.n7(m),!1)
return m},
d_(a){a.setAttribute("autocomplete","off")
a.readOnly=!0
a.addEventListener("focusin",A.aK(new A.mv(a)))},
p1(a){var s,r,q,p,o,n,m,l,k,j,i="login-page-email",h="login-email",g="login-page-password",f="login-password",e=v.G,d=e.document.createElement("form"),c=a?"login-page-form":"login-form"
d.id=c
s=e.document.createElement("div")
s.className="form-group"
r=e.document.createElement("label")
r.textContent="Email"
c=a?i:h
r.htmlFor=c
s.append(r)
q=e.document.createElement("input")
q.type="email"
c=a?i:h
q.id=c
q.name="email"
q.required=!0
A.d_(q)
s.append(q)
d.append(s)
p=e.document.createElement("div")
p.className="form-group"
o=e.document.createElement("label")
o.textContent="Password"
c=a?g:f
o.htmlFor=c
p.append(o)
n=e.document.createElement("input")
n.type="password"
c=a?g:f
n.id=c
n.name="password"
n.required=!0
A.d_(n)
p.append(n)
d.append(p)
m=e.document.createElement("div")
m.className="login-error-message"
c=a?"login-page-error":"login-error"
m.id=c
m.style.display="none"
d.append(m)
l=e.document.createElement("button")
l.type="submit"
l.className="login-submit-button"
l.textContent="Login"
d.append(l)
k=e.document.createElement("a")
k.href="#"
k.textContent="Don't have an account? Register"
k.className="login-toggle-link"
A.ar(k,"click",new A.mH(d,a),!1)
d.append(k)
j=e.document.createElement("a")
j.href="#"
j.textContent="Email me a sign-in link"
j.className="login-toggle-link"
A.ar(j,"click",new A.mI(d,a),!1)
d.append(j)
A.ar(d,"submit",new A.mJ(q,n,m,a,l),!1)
return d},
w8(a){var s,r,q,p,o,n,m,l="magic-page-email",k="magic-email",j=v.G,i=j.document.createElement("form"),h=a?"magic-page-form":"magic-form"
i.id=h
s=j.document.createElement("div")
s.className="form-group"
r=j.document.createElement("label")
r.textContent="Email"
h=a?l:k
r.htmlFor=h
s.append(r)
q=j.document.createElement("input")
q.type="email"
h=a?l:k
q.id=h
q.name="email"
q.required=!0
A.d_(q)
s.append(q)
i.append(s)
p=j.document.createElement("div")
p.className="login-error-message"
h=a?"magic-page-error":"magic-error"
p.id=h
p.style.display="none"
i.append(p)
o=j.document.createElement("div")
o.className="login-error-message"
h=a?"magic-page-status":"magic-status"
o.id=h
o.style.display="none"
i.append(o)
n=j.document.createElement("button")
n.type="submit"
n.className="login-submit-button"
n.textContent="Email me a sign-in link"
i.append(n)
m=j.document.createElement("a")
m.href="#"
m.textContent="Use a password instead"
m.className="login-toggle-link"
A.ar(m,"click",new A.mK(i,a),!1)
i.append(m)
A.ar(i,"submit",new A.mL(q,p,o,a,n),!1)
return i},
w9(a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d="register-page-name",c="register-name",b="register-page-email",a="register-email",a0="register-page-password",a1="register-password",a2="register-page-password-confirm",a3="register-password-confirm",a4=v.G,a5=a4.document.createElement("form"),a6=a7?"register-page-form":"register-form"
a5.id=a6
s=a4.document.createElement("div")
s.className="form-group"
r=a4.document.createElement("label")
r.textContent="Name"
a6=a7?d:c
r.htmlFor=a6
s.append(r)
q=a4.document.createElement("input")
q.type="text"
a6=a7?d:c
q.id=a6
q.name="name"
q.required=!0
A.d_(q)
s.append(q)
a5.append(s)
p=a4.document.createElement("div")
p.className="form-group"
o=a4.document.createElement("label")
o.textContent="Email"
a6=a7?b:a
o.htmlFor=a6
p.append(o)
n=a4.document.createElement("input")
n.type="email"
a6=a7?b:a
n.id=a6
n.name="email"
n.required=!0
A.d_(n)
p.append(n)
a5.append(p)
m=a4.document.createElement("div")
m.className="form-group"
l=a4.document.createElement("label")
l.textContent="Password"
a6=a7?a0:a1
l.htmlFor=a6
m.append(l)
k=a4.document.createElement("input")
k.type="password"
a6=a7?a0:a1
k.id=a6
k.name="password"
k.required=!0
A.d_(k)
m.append(k)
a5.append(m)
j=a4.document.createElement("div")
j.className="form-group"
i=a4.document.createElement("label")
i.textContent="Confirm Password"
a6=a7?a2:a3
i.htmlFor=a6
j.append(i)
h=a4.document.createElement("input")
h.type="password"
a6=a7?a2:a3
h.id=a6
h.name="password_confirmation"
h.required=!0
A.d_(h)
j.append(h)
a5.append(j)
g=a4.document.createElement("div")
g.className="login-error-message"
a6=a7?"register-page-error":"register-error"
g.id=a6
g.style.display="none"
a5.append(g)
f=a4.document.createElement("button")
f.type="submit"
f.className="login-submit-button"
f.textContent="Register"
a5.append(f)
e=a4.document.createElement("a")
e.href="#"
e.textContent="Already have an account? Login"
e.className="login-toggle-link"
A.ar(e,"click",new A.mM(a5,a7),!1)
a5.append(e)
A.ar(a5,"submit",new A.mN(q,n,k,h,g,a7,f),!1)
return a5},
n9(a,b,c){var s,r=a.parentNode
if(r==null)return
a.remove()
A:{if("register"===c){s=A.w9(b)
break A}if("magic"===c){s=A.w8(b)
break A}s=A.p1(b)
break A}r.appendChild(s)},
rg(){var s,r,q=A.qt().gfi().h(0,"next")
if(q!=null&&B.a.E(q,"/")&&!B.a.E(q,"//"))return q
s=v.G.window
r=s.__trellisPostAuthNext
s.__trellisPostAuthNext=null
if(typeof r=="string")if(B.a.E(r,"/")&&!B.a.E(r,"//"))return r
return"/dashboard"},
wi(a,b,c,d,e){var s,r=null,q=$.B;(q==null?$.B=new A.S(A.c([],t.P)):q).aX("User action: login_attempt",r,r,r)
e.disabled=!0
s=v.G.document.querySelector('meta[name="api-url"]')
if(s==null)s=A.aa(s)
new A.bt(s.content,new A.O(A.dg(0,0,!1),0,!1),A.dB(r,t.u)).av("/auth/login",A.ai(["email",a,"password",b],t.N,t.z)).ai(new A.mQ(d,e,c),t.b).bQ(new A.mR(e,c))},
wj(a,b,c,d,e){var s,r=null,q=$.B;(q==null?$.B=new A.S(A.c([],t.P)):q).aX("User action: magic_link_request",r,r,r)
e.disabled=!0
b.style.display="none"
c.style.display="none"
s=v.G.document.querySelector('meta[name="api-url"]')
if(s==null)s=A.aa(s)
new A.bt(s.content,new A.O(A.dg(0,0,!1),0,!1),A.dB(r,t.u)).av("/auth/magic-link",A.ai(["email",a],t.N,t.z)).ai(new A.mS(e,c),t.b).bQ(new A.mT(e,b))},
wk(a,b,c,d,e,f,g){var s,r=null,q=$.B;(q==null?$.B=new A.S(A.c([],t.P)):q).aX("User action: register_attempt",r,r,r)
if(c!==d){e.textContent="Passwords do not match"
e.style.display="block"
return}g.disabled=!0
s=v.G.document.querySelector('meta[name="api-url"]')
if(s==null)s=A.aa(s)
new A.bt(s.content,new A.O(A.dg(0,0,!1),0,!1),A.dB(r,t.u)).av("/auth/register",A.ai(["name",a,"email",b,"password",c,"password_confirmation",d],t.N,t.z)).ai(new A.mU(f,e,g),t.b).bQ(new A.mV(e,g))},
k2:function k2(a,b){this.a=a
this.b=b},
n6:function n6(a){this.a=a},
n7:function n7(a){this.a=a},
mv:function mv(a){this.a=a},
mH:function mH(a,b){this.a=a
this.b=b},
mI:function mI(a,b){this.a=a
this.b=b},
mJ:function mJ(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
mK:function mK(a,b){this.a=a
this.b=b},
mL:function mL(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
mM:function mM(a,b){this.a=a
this.b=b},
mN:function mN(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
mQ:function mQ(a,b,c){this.a=a
this.b=b
this.c=c},
mR:function mR(a,b){this.a=a
this.b=b},
mS:function mS(a,b){this.a=a
this.b=b},
mT:function mT(a,b){this.a=a
this.b=b},
mU:function mU(a,b,c){this.a=a
this.b=b
this.c=c},
mV:function mV(a,b){this.a=a
this.b=b},
xT(a,b){var s,r,q,p,o,n,m="appointments",l=A.bN("Appointments","member-appointments"),k=l.querySelector(".trellis-member-card-body")
if(k==null)k=A.aa(k)
s=v.G
r=s.document.createElement("div")
r.className="trellis-member-list"
k.appendChild(r)
q=s.document.createElement("p")
q.className="trellis-member-empty"
k.appendChild(q)
p=s.document.createElement("p")
p.className="trellis-member-empty"
p.textContent="Loading appointments\u2026"
k.appendChild(p)
s=t.N
o=$.aC()
k.appendChild(A.bL(m))
n=o.a
n===$&&A.K()
n.f.l(0,m,new A.nQ(new A.bc(A.xz(),r,A.i(s,t.m),A.i(s,s)),q,p))
return l},
vW(a){var s,r=v.G,q=r.document.createElement("div")
q.className="trellis-member-row-item"
s=r.document.createElement("span")
s.className="trellis-member-row-value"
s.textContent=A.r9(a)
q.appendChild(s)
return q},
r9(a){var s,r,q,p,o=a.h(0,"service_name"),n=J.A(o==null?"Appointment":o),m=A.wY(a.h(0,"starts_at"))
o=a.h(0,"status")
s=J.A(o==null?"":o)
r=A.c([n],t.s)
if(m.length!==0)r.push(m)
if(s.length!==0&&s!=="confirmed")r.push(s)
q=a.h(0,"price_cents")
if(typeof q=="number"&&q>0)r.push("$"+B.d.az(q/100,2))
o=a.h(0,"intake_status")
p=J.A(o==null?"":o)
if(p.length!==0&&p!=="done"&&p!=="complete")r.push("intake: "+p)
return B.c.ag(r," \xb7 ")},
wY(a){var s,r,q,p
if(typeof a!="string"||a.length===0)return""
s=A.tY(a)
if(s==null)return""
r=s.ft()
q=B.a.b0(B.b.j(A.oL(r)),2,"0")
p=B.a.b0(B.b.j(A.oM(r)),2,"0")
return""+A.dO(r)+"-"+B.a.b0(B.b.j(A.kr(r)),2,"0")+"-"+B.a.b0(B.b.j(A.kq(r)),2,"0")+" "+q+":"+p},
nQ:function nQ(a,b,c){this.a=a
this.b=b
this.c=c},
nN:function nN(){},
nO:function nO(){},
nP:function nP(){},
xU(a,b){var s,r,q,p,o,n,m,l,k="notifications",j="messages",i="appointments",h="orders",g="village_standing",f=A.bN("Welcome","member-home"),e=f.querySelector(".trellis-member-card-body")
if(e==null)e=A.aa(e)
s=v.G
r=s.document.createElement("p")
r.className="trellis-member-hello"
e.appendChild(r)
A.au(r,"\u2026")
q=s.document.createElement("div")
q.className="trellis-member-chips"
e.appendChild(q)
s=new A.nT(q)
p=s.$2(k,"unread")
o=s.$2(j,"conversations")
n=s.$2(i,i)
m=s.$2(h,h)
l=s.$2(g,"village")
s=new A.o_($.aC())
s.$2("profile",new A.nU(r))
s.$2(k,new A.nV(p))
s.$2(j,new A.nW(o))
s.$2(i,new A.nX(n))
s.$2(h,new A.nY(m))
s.$2(g,new A.nZ(l))
return f},
wq(a){var s,r
if(a.length===0)return!1
try{s=A.rE(a).f5(new A.O(Date.now(),0,!1).df())
return s}catch(r){return!1}},
nT:function nT(a){this.a=a},
o_:function o_(a){this.a=a},
nU:function nU(a){this.a=a},
nV:function nV(a){this.a=a},
nW:function nW(a){this.a=a},
nX:function nX(a){this.a=a},
nR:function nR(){},
nS:function nS(){},
nY:function nY(a){this.a=a},
nZ:function nZ(a){this.a=a},
xV(a,b){var s,r,q,p,o,n="messages",m=A.bN("Messages","member-messages"),l=m.querySelector(".trellis-member-card-body")
if(l==null)l=A.aa(l)
s=v.G
r=s.document.createElement("div")
r.className="trellis-member-list"
l.appendChild(r)
q=s.document.createElement("p")
q.className="trellis-member-empty"
q.textContent="No conversations yet."
q.hidden=!0
l.appendChild(q)
s=t.N
p=$.aC()
l.appendChild(A.bL(n))
o=p.a
o===$&&A.K()
o.f.l(0,n,new A.o3(new A.bc(A.xC(),r,A.i(s,t.m),A.i(s,s)),q))
return m},
vX(a){var s,r,q=v.G,p=q.document.createElement("div")
p.className="trellis-member-row-item"
s=a.h(0,"unread_count")
if(A.hF(s==null?0:s)>0)p.classList.add("is-unread")
r=q.document.createElement("span")
r.className="trellis-member-row-value"
r.textContent=A.ra(a)
p.appendChild(r)
return p},
ra(a){var s,r,q,p,o=a.h(0,"with_name")
if(o==null)o=a.h(0,"title")
s=J.A(o==null?"Conversation":o)
o=a.h(0,"unread_count")
r=A.hF(o==null?0:o)
q=A.nJ(A.aJ(a.h(0,"last_message_at")))
p=r>0?" \xb7 "+A.d(r)+" unread":""
return q.length===0?s+p:s+q+p},
o3:function o3(a,b){this.a=a
this.b=b},
o0:function o0(){},
o1:function o1(){},
o2:function o2(){},
xW(a,b){var s,r,q,p,o,n,m="notifications",l=A.bN("Notifications","member-notifications"),k=l.querySelector(".trellis-member-card-body")
if(k==null)k=A.aa(k)
s=v.G
r=s.document.createElement("div")
r.className="trellis-member-list"
k.appendChild(r)
q=s.document.createElement("p")
q.className="trellis-member-empty"
q.textContent="No notifications yet."
q.hidden=!0
k.appendChild(q)
p=s.document.createElement("button")
p.type="button"
p.className="trellis-btn trellis-btn--ghost"
p.textContent="Mark all read"
p.hidden=!0
k.appendChild(p)
s=t.N
o=$.aC()
k.appendChild(A.bL(m))
n=o.a
n===$&&A.K()
n.f.l(0,m,new A.o7(new A.bc(A.xE(),r,A.i(s,t.m),A.i(s,s)),q,p))
A.ar(p,"click",new A.o8(o),!1)
return l},
vY(a){var s,r,q,p,o=v.G,n=o.document.createElement("div")
n.className="trellis-member-row-item is-unread"
s=o.document.createElement("span")
s.className="trellis-member-row-value"
s.textContent=A.rc(a)
n.appendChild(s)
r=a.h(0,"id")
q=A.d(r==null?"":r)
if(a.h(0,"read_at")==null&&q.length!==0){p=o.document.createElement("button")
p.type="button"
p.className="trellis-member-row-action"
p.textContent="Mark read"
A.ar(p,"click",new A.mA($.aC().gaU(),q),!1)
n.appendChild(p)}return n},
rc(a){var s,r,q=a.h(0,"title")
if(q==null)q=a.h(0,"body")
s=J.A(q==null?"Notification":q)
r=A.nJ(A.aJ(a.h(0,"created_at")))
return r.length===0?s:s+" \xb7 "+r},
o7:function o7(a,b,c){this.a=a
this.b=b
this.c=c},
o4:function o4(){},
o5:function o5(){},
o6:function o6(){},
o8:function o8(a){this.a=a},
mA:function mA(a,b){this.a=a
this.b=b},
xX(a,b){var s,r,q,p,o,n=A.bN("Orders","member-orders"),m=n.querySelector(".trellis-member-card-body")
if(m==null)m=A.aa(m)
s=v.G
r=s.document.createElement("div")
r.className="trellis-member-list"
m.appendChild(r)
q=s.document.createElement("p")
q.className="trellis-member-empty"
q.textContent="Loading orders\u2026"
m.appendChild(q)
s=t.N
p=$.aC()
m.appendChild(A.bL("orders"))
o=p.a
o===$&&A.K()
o.f.l(0,"orders",new A.oc(new A.bc(A.xG(),r,A.i(s,t.m),A.i(s,s)),q))
return n},
vZ(a){var s,r=v.G,q=r.document.createElement("div")
q.className="trellis-member-row-item"
s=r.document.createElement("span")
s.className="trellis-member-row-value"
s.textContent=A.r8(a)
q.appendChild(s)
return q},
r8(a){var s,r,q=a.h(0,"id"),p=a.h(0,"status"),o=J.A(p==null?"":p),n=a.h(0,"total_cents")
if(n==null)n=a.h(0,"total")
p=a.h(0,"created_at")
s=A.wX(p==null?a.h(0,"created"):p)
r=A.c([q!=null?"Order #"+A.d(q):"Order"],t.s)
if(o.length!==0)r.push(o)
if(typeof n=="number"&&n>0)r.push("$"+B.d.az(n/100,2))
if(s.length!==0)r.push(s)
return B.c.ag(r," \xb7 ")},
wX(a){if(typeof a!="string"||a.length===0)return""
return A.nJ(a)},
oc:function oc(a,b){this.a=a
this.b=b},
o9:function o9(){},
oa:function oa(){},
ob:function ob(){},
bN(a,b){var s,r,q=v.G,p=q.document.createElement("section")
p.className="trellis-member-card"
p.id=b
s=q.document.createElement("h2")
s.className="trellis-member-card-title"
s.textContent=a
p.appendChild(s)
r=q.document.createElement("div")
r.className="trellis-member-card-body"
p.appendChild(r)
return p},
au(a,b){if($.rp.h(0,a)===b)return
if(!J.k(a.textContent,b))a.textContent=b
$.rp.l(0,a,b)},
rL(a,b){var s=a.ownerDocument
if(J.k(s==null?null:s.activeElement,a))return
if(!J.k(a.value,b))a.value=b},
bL(a){var s=v.G.document.createElement("span")
s.hidden=!0
s.setAttribute("data-bind",a)
return s},
nJ(a){var s,r,q,p,o=36e8
if(a==null||a.length===0)return""
s=A.rE(a)
r=new A.O(Date.now(),0,!1).df().aH(s).a
if(r<0){r=0-r
q=B.b.V(r,6e7)
if(q<60)return"in "+q+"m"
r=B.b.V(r,o)
if(r<24)return"in "+r+"h"
return"in "+B.d.eY(r/24)+"d"}q=B.b.V(r,6e7)
if(q<1)return"just now"
if(q<60)return""+q+"m ago"
q=B.b.V(r,o)
if(q<24)return""+q+"h ago"
r=B.b.V(r,864e8)
if(r<7)return""+r+"d ago"
p=A.ox(B.a.p(s.ft().fs(),0,10)+"T00:00:00Z")
return B.bk[A.uF(p)-1]+" "+B.aN[A.kr(p)-1]+" "+A.kq(p)},
bc:function bc(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
k8:function k8(a,b){this.a=a
this.b=b},
xY(a,b){var s,r,q,p,o,n="sessions",m=A.bN("Sessions","member-sessions"),l=m.querySelector(".trellis-member-card-body")
if(l==null)l=A.aa(l)
s=v.G
r=s.document.createElement("div")
r.className="trellis-member-list"
l.appendChild(r)
q=s.document.createElement("p")
q.className="trellis-member-empty"
q.textContent="Loading sessions\u2026"
l.appendChild(q)
s=t.N
p=$.aC()
l.appendChild(A.bL(n))
o=p.a
o===$&&A.K()
o.f.l(0,n,new A.og(new A.bc(A.xI(),r,A.i(s,t.m),A.i(s,s)),q))
return m},
w_(a){var s,r,q=v.G,p=q.document.createElement("div")
p.className="trellis-member-row-item"
if(J.k(a.h(0,"current"),!0))p.classList.add("is-current")
s=q.document.createElement("span")
s.className="trellis-member-row-value"
s.textContent=A.rb(a)
p.appendChild(s)
if(!J.k(a.h(0,"current"),!0)){r=q.document.createElement("button")
r.type="button"
r.className="trellis-member-row-action trellis-member-row-action--danger"
r.textContent="Revoke"
q=a.h(0,"id")
A.ar(r,"click",new A.mz(r,J.A(q==null?0:q)),!1)
p.appendChild(r)}return p},
rb(a){var s=a.h(0,"kind"),r=J.A(s==null?"session":s),q=A.nJ(A.aJ(a.h(0,"last_used_at"))),p=J.k(a.h(0,"current"),!0)?" \xb7 this device":"",o=q.length===0?"never used":"active "+q
return r+" "+o+p},
og:function og(a,b){this.a=a
this.b=b},
od:function od(){},
oe:function oe(){},
of:function of(){},
mz:function mz(a,b){this.a=a
this.b=b},
xZ(a,b){var s,r,q,p,o,n,m,l="site_status",k=A.bN("Your sites","member-site"),j=k.querySelector(".trellis-member-card-body")
if(j==null)j=A.aa(j)
s=v.G
r=s.document.createElement("div")
r.className="trellis-member-list"
j.appendChild(r)
q=s.document.createElement("div")
q.className="trellis-member-list"
j.appendChild(q)
p=s.document.createElement("p")
p.className="trellis-member-empty"
p.textContent="Loading\u2026"
j.appendChild(p)
s=t.N
o=t.m
n=$.aC()
j.appendChild(A.bL(l))
m=n.a
m===$&&A.K()
m.f.l(0,l,new A.on(new A.bc(A.xL(),r,A.i(s,o),A.i(s,s)),new A.bc(A.xK(),q,A.i(s,o),A.i(s,s)),p))
return k},
wO(a){var s,r,q,p=v.G,o=p.document.createElement("div")
o.className="trellis-member-row-item"
s=p.document.createElement("span")
s.className="trellis-member-row-value"
r=a.h(0,"domain")
s.textContent="Live \u2014 "+A.d(r==null?"":r)
o.appendChild(s)
q=p.document.createElement("a")
q.className="trellis-member-row-link"
q.textContent="Open"
p=a.h(0,"domain")
q.href="https://"+A.d(p==null?"":p)
q.target="_blank"
o.appendChild(q)
return o},
wJ(a){var s,r=v.G,q=r.document.createElement("div")
q.className="trellis-member-row-item"
s=r.document.createElement("span")
s.className="trellis-member-row-value"
s.textContent=A.ri(a)
q.appendChild(s)
return q},
ri(a){var s,r,q=a.h(0,"domain")
if(q==null)q=a.h(0,"name")
s=J.A(q==null?"request":q)
q=a.h(0,"status")
r=J.A(q==null?"":q)
return r.length===0?s:s+" \u2014 "+r},
on:function on(a,b,c){this.a=a
this.b=b
this.c=c},
oh:function oh(){},
oi:function oi(){},
oj:function oj(){},
ok:function ok(){},
ol:function ol(){},
om:function om(){},
y_(a,b){var s,r,q,p="village_standing",o={},n=A.bN("Village","member-village"),m=n.querySelector(".trellis-member-card-body")
if(m==null)m=A.aa(m)
s=v.G.document.createElement("p")
s.className="trellis-member-empty"
s.textContent="Loading\u2026"
m.appendChild(s)
o.a=null
r=$.aC()
m.appendChild(A.bL(p))
q=r.a
q===$&&A.K()
q.f.l(0,p,new A.oo(o,m,s))
return n},
oo:function oo(a,b,c){this.a=a
this.b=b
this.c=c},
v9(a){var s,r,q,p=null
if(!t.f.b(a))return p
s=a.h(0,"html")
if(typeof s!="string"||s.length===0)return p
r=a.h(0,"v")
r=r==null?p:J.A(r)
if(r==null)r=""
q=a.h(0,"source")
q=q==null?p:J.A(q)
return new A.e2(r,s,q==null?"cache":q)},
uY(a,b){var s,r,q,p=null,o=$.kT.h(0,a)
if(o==null)o=A.qj(a)
s=o==null?p:new A.b2(o.b)
r=s==null?p:s.a
if(r==null||r.length===0)return p
q=new A.m7(r)
return q.ae(q.bI(0,p).a,new A.bF(b,p))},
uW(a){var s,r=$.kT.h(0,a)
if(r!=null)return r
s=A.qj(a)
if(s!=null)$.kT.l(0,a,s)
return s},
qj(a){var s,r,q
try{s=v.G.window.localStorage.getItem("trellis_tpl_"+a)
if(s==null)return null
r=A.v9(B.e.X(s,null))
return r}catch(q){return null}},
oQ(a,b,c,d){var s,r=new A.e2(b,c,d)
$.kT.l(0,a,r)
try{v.G.window.localStorage.setItem("trellis_tpl_"+a,B.e.ar(r.dd(),null))}catch(s){}},
b2:function b2(a){this.a=a},
e2:function e2(a,b,c){this.a=a
this.b=b
this.c=c},
kR:function kR(){this.a=$},
kS:function kS(a,b,c){this.a=a
this.b=b
this.c=c},
ar(a,b,c,d){var s=A.wZ(new A.lA(c),t.m)
s=s==null?null:A.aK(s)
if(s!=null)a.addEventListener(b,s,!1)
return new A.eb(a,b,s,!1)},
wZ(a,b){var s=$.x
if(s===B.h)return a
return s.eJ(a,b)},
oz:function oz(a,b){this.a=a
this.$ti=b},
eb:function eb(a,b,c,d){var _=this
_.b=a
_.c=b
_.d=c
_.e=d},
lA:function lA(a){this.a=a},
nz(){var s=0,r=A.t(t.H)
var $async$nz=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:s=2
return A.j(A.nd(new A.nA(),new A.nB()),$async$nz)
case 2:return A.q(null,r)}})
return A.r($async$nz,r)},
nB:function nB(){},
nA:function nA(){},
xP(a){if(typeof dartPrint=="function"){dartPrint(a)
return}if(typeof console=="object"&&typeof console.log!="undefined"){console.log(a)
return}if(typeof print=="function"){print(a)
return}throw"Unable to print message: "+String(a)},
ui(a,b,c,d,e,f){var s=a[b]()
return s},
qm(a){var s=$.B
return new A.kA(s==null?$.B=new A.S(A.c([],t.P)):s,a)},
rE(a){var s,r=B.a.a3(a),q=A.y2(r," ","T",0)
if(!B.a.k_(q,"Z")){r=A.fR("[+-]\\d{2}:?\\d{2}$",!1)
s=r.b.test(q)}else s=!0
return A.ox(!s?q+"Z":q).df()}},B={}
var w=[A,J,B]
var $={}
A.eS.prototype={
sjJ(a){var s,r=this
if(J.k(a,r.c))return
if(a==null){r.ck()
r.c=null
return}s=r.a.$0()
if(a.f6(s)){r.ck()
r.c=a
return}if(r.b==null)r.b=A.aT(a.aH(s),r.gcK())
else if(r.c.f5(a)){r.ck()
r.b=A.aT(a.aH(s),r.gcK())}r.c=a},
ck(){var s=this.b
if(s!=null)s.a2()
this.b=null},
ja(){var s=this,r=s.a.$0(),q=s.c
q.toString
if(!r.f6(q)){s.b=null
q=s.d
if(q!=null)q.$0()}else s.b=A.aT(q.aH(r),s.gcK())}}
A.i_.prototype={
aT(){var s=0,r=A.t(t.H),q=this
var $async$aT=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:s=2
return A.j(q.a.$0(),$async$aT)
case 2:s=3
return A.j(q.b.$0(),$async$aT)
case 3:return A.q(null,r)}})
return A.r($async$aT,r)},
kC(){return A.ua(new A.i3(this),new A.i4(this))},
iJ(){return A.u8(new A.i0(this))},
ed(){return A.u9(new A.i1(this),new A.i2(this))}}
A.i3.prototype={
$0(){var s=0,r=A.t(t.m),q,p=this,o
var $async$$0=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:o=p.a
s=3
return A.j(o.aT(),$async$$0)
case 3:q=o.ed()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$$0,r)},
$S:69}
A.i4.prototype={
$1(a){return this.fC(a)},
$0(){return this.$1(null)},
fC(a){var s=0,r=A.t(t.m),q,p=this,o
var $async$$1=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:o=p.a
s=3
return A.j(o.a.$1(a),$async$$1)
case 3:q=o.iJ()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$$1,r)},
$S:29}
A.i0.prototype={
$1(a){return this.fB(a)},
$0(){return this.$1(null)},
fB(a){var s=0,r=A.t(t.m),q,p=this,o
var $async$$1=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:o=p.a
s=3
return A.j(o.b.$0(),$async$$1)
case 3:q=o.ed()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$$1,r)},
$S:29}
A.i1.prototype={
$1(a){var s,r,q,p=$.ab().ga0(),o=p.a,n=a.hostElement
n.toString
s=a.viewConstraints
r=$.rd
$.rd=r+1
q=new A.hc(r,o,A.pT(n),A.pQ(n))
q.dw(r,o,n,s)
p.fk(q,a)
return r},
$S:43}
A.i2.prototype={
$1(a){return $.ab().ga0().eW(a)},
$S:14}
A.i6.prototype={}
A.mE.prototype={
$1(a){var s=A.aL().b
s=s==null?null:s.canvasKitBaseUrl
return(s==null?"https://www.gstatic.com/flutter-canvaskit/c416acfeb8126e097f758c664aaa3da929e27da0/":s)+a},
$S:38}
A.kH.prototype={
iR(){var s,r,q,p,o,n,m=this,l=m.r
if(l!=null){l.delete()
m.r=null
l=m.w
if(l!=null)l.delete()
m.w=null}m.r=$.am.a9().TypefaceFontProvider.Make()
l=$.am.a9().FontCollection.Make()
m.w=l
l.enableFontFallback()
m.w.setDefaultFontManager(m.r)
l=m.f
l.I(0)
for(s=m.d,r=s.length,q=v.G,p=0;p<s.length;s.length===r||(0,A.M)(s),++p){o=s[p]
n=o.a
m.r.registerFont(o.b,n)
J.eR(l.aw(n,new A.kI()),new q.window.flutterCanvasKit.Font(o.c))}for(s=m.e,p=0;!1;++p){o=s[p]
r=o.a
m.r.registerFont(o.b,r)
J.eR(l.aw(r,new A.kJ()),new q.window.flutterCanvasKit.Font(o.c))}},
ah(a){return this.ko(a)},
ko(a9){var s=0,r=A.t(t.x),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8
var $async$ah=A.u(function(b0,b1){if(b0===1)return A.p(b1,r)
for(;;)switch(s){case 0:a7=A.c([],t.gp)
for(o=a9.a,n=o.length,m=!1,l=0;l<o.length;o.length===n||(0,A.M)(o),++l){k=o[l]
j=k.a
if(j==="Roboto")m=!0
for(i=k.b,h=i.length,g=0;g<i.length;i.length===h||(0,A.M)(i),++g){f=i[g]
e=$.hG
d=f.a
a7.push(p.aM(d,e.cd(d),j))}}if(!m)a7.push(p.aM("Roboto",$.tq(),"Roboto"))
c=A.i(t.N,t.Y)
b=A.c([],t.do)
a8=J
s=3
return A.j(A.oB(a7,t.W),$async$ah)
case 3:o=a8.ah(b1)
case 4:if(!o.m()){s=5
break}n=o.gn()
j=n.b
i=n.a
if(j!=null)b.push(new A.aG(i,j))
else{n=n.c
n.toString
c.l(0,i,n)}s=4
break
case 5:o=$.eQ().aZ()
s=6
return A.j(o,$async$ah)
case 6:a=A.c([],t.s)
for(o=b.length,n=t.k,j=$.am.a,i=p.d,h=v.G,e=t.t,l=0;l<b.length;b.length===o||(0,A.M)(b),++l){d=b[l]
a0=d.a
a1=null
a2=d.b
a1=a2
a3=J.os(a1.a)
d=$.am.b
if(d===$.am)A.ao(A.oF(j))
d=d.Typeface.MakeFreeTypeFaceFromData(n.a(B.k.gaE(a3)))
a4=a1.c
if(d!=null){a.push(a0)
a5=new h.window.flutterCanvasKit.Font(d)
a6=A.ki(A.c([0],e))
a5.getGlyphBounds(a6,null,null)
i.push(new A.cc(a4,a3,d))}else{d=$.aX()
a6=a1.b
d.$1("Failed to load font "+a4+" at "+a6)
$.aX().$1("Verify that "+a6+" contains a valid font.")
c.l(0,a0,new A.dn())}}p.kM()
q=new A.da()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$ah,r)},
kM(){var s,r,q,p,o,n,m=new A.kK()
for(s=this.c,r=s.length,q=this.d,p=0;p<s.length;s.length===r||(0,A.M)(s),++p){o=s[p]
n=m.$3(o.a,o.b,o.c)
if(n!=null)q.push(n)}B.c.I(s)
this.iR()},
aM(a,b,c){return this.hK(a,b,c)},
hK(a,b,c){var s=0,r=A.t(t.W),q,p=2,o=[],n=this,m,l,k,j,i
var $async$aM=A.u(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:j=null
p=4
s=7
return A.j(A.hM(b),$async$aM)
case 7:m=e
if(!m.gd1()){$.aX().$1("Font family "+c+" not found (404) at "+b)
q=new A.c_(a,null,new A.fj())
s=1
break}s=8
return A.j(A.u2(m.gfe().a),$async$aM)
case 8:j=e
p=2
s=6
break
case 4:p=3
i=o.pop()
l=A.Q(i)
$.aX().$1("Failed to load font "+c+" at "+b)
$.aX().$1(J.A(l))
q=new A.c_(a,null,new A.dm())
s=1
break
s=6
break
case 3:s=2
break
case 6:n.a.v(0,c)
q=new A.c_(a,new A.dW(j,b,c),null)
s=1
break
case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$aM,r)},
I(a){}}
A.kI.prototype={
$0(){return A.c([],t.O)},
$S:25}
A.kJ.prototype={
$0(){return A.c([],t.O)},
$S:25}
A.kK.prototype={
$3(a,b,c){var s=J.os(a),r=$.am.a9().Typeface.MakeFreeTypeFaceFromData(t.k.a(B.k.gaE(s)))
if(r!=null)return A.uN(s,c,r)
else{$.aX().$1("Failed to load font "+c+" at "+b)
$.aX().$1("Verify that "+b+" contains a valid font.")
return null}},
$S:44}
A.cc.prototype={}
A.dW.prototype={}
A.c_.prototype={}
A.iD.prototype={}
A.it.prototype={
ghZ(){var s,r,q,p=this.f
if(p===$){if(A.aL().geK()===B.V)s=new A.le()
else{r=t.N
q=t.ew
s=new A.kH(A.dz(r),A.c([],t.d6),A.c([],q),A.c([],q),A.i(r,t.l))}this.f!==$&&A.Y()
p=this.f=s}return p},
aZ(){var s=0,r=A.t(t.H),q,p=this,o
var $async$aZ=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:o=p.e
q=o==null?p.e=new A.iw(p).$0():o
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$aZ,r)}}
A.iu.prototype={
$1(a){var s=new A.ct(A.ac(v.G.document,"flt-canvas-container"),a,new A.aA(new A.C($.x,t.D),t.h))
s.dv(a)
return s},
$S:59}
A.iv.prototype={
$1(a){var s=new A.cs(a,new A.aA(new A.C($.x,t.D),t.h))
s.dv(a)
return s},
$S:71}
A.iw.prototype={
$0(){var s=0,r=A.t(t.b),q=this,p,o,n
var $async$$0=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:o=v.G
s=o.window.flutterCanvasKit!=null?2:4
break
case 2:o=o.window.flutterCanvasKit
o.toString
$.am.b=o
s=3
break
case 4:s=o.window.flutterCanvasKitLoaded!=null?5:7
break
case 5:o=o.window.flutterCanvasKitLoaded
o.toString
n=$.am
s=8
return A.j(A.d6(o,t.m),$async$$0)
case 8:n.b=b
s=6
break
case 7:n=$.am
s=9
return A.j(A.hK(),$async$$0)
case 9:n.b=b
o.window.flutterCanvasKit=$.am.a9()
case 6:case 3:o=q.a
p=A.tL()
o.a=p
p.eS()
$.tK.b=o
o=A.vb(o.h0(),t.H)
s=10
return A.j(o,$async$$0)
case 10:return A.q(null,r)}})
return A.r($async$$0,r)},
$S:15}
A.f_.prototype={
dv(a){var s=this
s.r=s.a.eC(B.O,s.gfa())
s.cB()
s.cz()},
gdu(){var s=A.aL().b
s=s==null?null:s.canvasKitForceCpuOnly
if(s==null?!1:s){this.d="canvasKitForceCpuOnly is set to true"
return!1}s=$.mC
if((s==null?$.mC=A.r_():s)===-1){this.d="webGLVersion is -1"
return!1}if(this.e)return!1
return!0},
gia(){$===$&&A.K()
return $},
cz(){var s=0,r=A.t(t.H),q=this
var $async$cz=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:q.dQ()
q.w.bR()
return A.q(null,r)}})
return A.r($async$cz,r)},
ku(){var s=this
s.gia().bR()
s.d9(s.a.eC(B.O,s.gfa()))},
iQ(){var s,r,q,p,o=this
if(o.gdu())try{r=o.c
if(r!=null)r.dispose()
r=$.am.a9()
q=o.y
q.toString
q=r.MakeOnScreenGLSurface.apply(r,[q,1,1,v.G.window.flutterCanvasKit.ColorSpace.SRGB,0,0])
o.c=q
if(q==null)A.ao(A.a8("Failed to initialize CanvasKit SkSurface."))}catch(p){s=A.Q(p)
o.e=!0
o.d="failed to create GrContext. Error: "+A.d(s)
o.ef()}else o.ef()},
hF(){var s=this,r=$.mC
if(r==null)r=$.mC=A.r_()
s.f=s.dZ({antialias:0,majorVersion:r})
r=$.am.a9().MakeGrContext(s.f)
s.y=r
if(r==null){s.e=!0
s.d="failed to create GrContext."}},
dQ(){if(this.gdu())this.hF()
this.iQ()},
ef(){var s,r=this
if(!$.pL){$.pL=!0
$.aX().$1("WARNING: Falling back to CPU-only rendering. Reason: "+A.d(r.d))}s=r.c
if(s!=null)s.dispose()
r.c=r.dR()},
d9(a){return this.kK(a)},
kK(a){var s=0,r=A.t(t.H),q=this,p
var $async$d9=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:p=q.c
if(p!=null)p.dispose()
q.y=q.c=null
q.r=a
q.cB()
q.dQ()
return A.q(null,r)}})
return A.r($async$d9,r)}}
A.cs.prototype={
dZ(a){var s=$.am.a9(),r=this.r
r===$&&A.K()
return J.a3(s.GetWebGLContext(r,a))},
dR(){var s=$.am.a9(),r=this.r
r===$&&A.K()
return s.MakeSWCanvasSurface(r)},
cB(){},
$ioJ:1}
A.ct.prototype={
dZ(a){var s=$.am.a9(),r=this.r
r===$&&A.K()
return J.a3(s.GetWebGLContext(r,a))},
dR(){var s=$.am.a9(),r=this.r
r===$&&A.K()
return s.MakeSWCanvasSurface(r)},
cB(){var s=this.r
s===$&&A.K()
this.Q.appendChild(s)},
$ioK:1}
A.dd.prototype={
eC(a,b){var s=this.dP(a),r=A.ag(new A.ix(this,b,s))
this.a.l(0,s,r)
s.addEventListener("webglcontextlost",r)
return s}}
A.ix.prototype={
$1(a){var s,r,q
this.b.$0()
s=this.a
r=this.c
q=s.a.C(0,r)
if(q!=null)r.removeEventListener("webglcontextlost",q)
s.eV(r)},
$S:1}
A.c8.prototype={
dP(a){return new v.G.OffscreenCanvas(a.a,a.b)},
eV(a){}}
A.ca.prototype={
dP(a){var s,r,q,p=A.ru(null,null),o=a.a
p.width=o
s=a.b
p.height=s
r=$.aO().gW()
q=p.style
A.w(q,"width",A.d(o/r)+"px")
A.w(q,"height",A.d(s/r)+"px")
A.w(q,"position","absolute")
return p},
eV(a){a.remove()}}
A.f3.prototype={
j(a){return A.fr(this.a,"[","]")}}
A.f7.prototype={}
A.kd.prototype={
cW(a){return this.b.aw(a,new A.ke(this,a))},
eS(){return this.a.eT()}}
A.ke.prototype={
$0(){var s=this.b,r=A.ac(v.G.document,"flt-scene")
s.gZ().dq(r)
return new A.c7(s,new A.fS(),new A.f4(),r)},
$S:45}
A.c7.prototype={}
A.kj.prototype={
cW(a){return this.c.aw(a,new A.kk(this,a))},
eS(){return this.a.eT()}}
A.kk.prototype={
$0(){return A.uC(this.b,this.a)},
$S:63}
A.c9.prototype={}
A.ks.prototype={}
A.cQ.prototype={}
A.fS.prototype={}
A.dV.prototype={
eT(){var s=this.b.$1(this.a)
this.c.push(s)
return s}}
A.fH.prototype={}
A.fJ.prototype={}
A.kO.prototype={}
A.bQ.prototype={
S(){return"CanvasKitVariant."+this.b}}
A.jo.prototype={
geK(){var s=this.b,r=s==null?null:s.canvasKitVariant
return A.u5(B.bl,r==null?"auto":r)},
gf9(){var s=this.b
return s==null?null:s.nonce}}
A.ff.prototype={
gjR(){var s,r=v.G,q=r.window,p=q.devicePixelRatio
if(p===0)p=1
r=r.window.visualViewport
s=r==null?null:r.scale
r=p*(s==null?1:s)
return r},
gW(){var s,r=v.G,q=r.window.devicePixelRatio
if(q===0)q=1
r=r.window.visualViewport
s=r==null?null:r.scale
return q*(s==null?1:s)}}
A.iX.prototype={
$1(a){return this.a.warn(a)},
$S:65}
A.j_.prototype={
$1(a){a.toString
return A.aI(a)},
$S:66}
A.nI.prototype={
$1(a){a.toString
return A.aa(a)},
$S:16}
A.fn.prototype={
gfW(){return this.b.status},
gd1(){var s=this.b,r=s.status>=200&&s.status<300,q=s.status,p=s.status,o=s.status>307&&s.status<400
return r||q===0||p===304||o},
gfe(){var s=this
if(!s.gd1())throw A.a(new A.jw(s.a,s.gfW()))
return new A.jx(s.b)},
$ipV:1}
A.jx.prototype={
c4(a){var s=0,r=A.t(t.H),q=this,p,o,n,m
var $async$c4=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:m=q.a.body.getReader()
p=t.bm
case 2:s=4
return A.j(A.va(m),$async$c4)
case 4:o=c
if(o.done){s=3
break}n=o.value
n.toString
a.$1(p.a(n))
s=2
break
case 3:return A.q(null,r)}})
return A.r($async$c4,r)}}
A.jw.prototype={
j(a){return'Flutter Web engine failed to fetch "'+this.a+'". HTTP request succeeded, but the server responded with HTTP status '+this.b+"."}}
A.jv.prototype={
j(a){return'Flutter Web engine failed to complete HTTP request to fetch "'+this.a+'": '+A.d(this.b)}}
A.j0.prototype={
$1(a){a.toString
return t.k.a(a)},
$S:88}
A.ly.prototype={
$1(a){a.toString
return A.aa(a)},
$S:16}
A.iY.prototype={
$1(a){a.toString
return A.aa(a)},
$S:16}
A.f9.prototype={}
A.dh.prototype={}
A.ng.prototype={
$2(a,b){this.a.$2(B.c.eL(a,t.m),b)},
$S:84}
A.na.prototype={
$1(a){var s=A.oS(a)
if(B.bR.t(0,B.c.gd5(s.gfd())))return s.j(0)
v.G.window.console.error("URL rejected by TrustedTypes policy flutter-engine: "+a+"(download prevented)")
return null},
$S:95}
A.cf.prototype={
m(){var s=++this.b,r=this.a
if(s>r.length)throw A.a(A.az("Iterator out of bounds"))
return s<r.length},
gn(){return this.$ti.c.a(this.a.item(this.b))}}
A.e9.prototype={
gq(a){return new A.cf(this.a,this.$ti.i("cf<1>"))},
gk(a){return J.a3(this.a.length)}}
A.cx.prototype={}
A.c0.prototype={}
A.dp.prototype={}
A.nj.prototype={
$1(a){if(a.length!==1)throw A.a(A.bP(u.g))
this.a.a=B.c.gT(a)},
$S:96}
A.nk.prototype={
$1(a){return this.a.v(0,a)},
$S:97}
A.nl.prototype={
$1(a){var s,r
t.a.a(a)
s=A.aI(a.h(0,"family"))
r=J.ou(t.j.a(a.h(0,"fonts")),new A.ni(),t.c2)
r=A.aQ(r,r.$ti.i("a4.E"))
return new A.c0(s,r)},
$S:103}
A.ni.prototype={
$1(a){var s,r,q,p=t.N,o=A.i(p,p)
for(p=t.a.a(a).gaf(),p=p.gq(p),s=null;p.m();){r=p.gn()
q=r.a
r=r.b
if(q==="asset"){A.aI(r)
s=r}else o.l(0,q,A.d(r))}if(s==null)throw A.a(A.bP("Invalid Font manifest, missing 'asset' key on font."))
return new A.cx(s,o)},
$S:77}
A.ap.prototype={}
A.fj.prototype={}
A.dm.prototype={}
A.dn.prototype={}
A.da.prototype={}
A.bX.prototype={
S(){return"DebugEngineInitializationState."+this.b}}
A.nv.prototype={
$2(a,b){var s,r
for(s=$.bK.length,r=0;r<$.bK.length;$.bK.length===s||(0,A.M)($.bK),++r)$.bK[r].$0()
return A.oA(new A.bz(),t.cJ)},
$S:51}
A.nw.prototype={
$0(){var s=0,r=A.t(t.H),q
var $async$$0=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:q=$.eQ().aZ()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$$0,r)},
$S:18}
A.jn.prototype={
$1(a){return this.a.$1(a)},
$S:14}
A.jp.prototype={
$1(a){return A.ow(this.a.$1(a))},
$0(){return this.$1(null)},
$S:26}
A.jq.prototype={
$0(){return A.ow(this.a.$0())},
$S:42}
A.jm.prototype={
$1(a){return A.ow(this.a.$1(a))},
$0(){return this.$1(null)},
$S:26}
A.iN.prototype={
$2(a,b){this.a.bp(new A.iL(a),new A.iM(b),t.b)},
$S:52}
A.iL.prototype={
$1(a){var s=this.a
s.call(s,a)},
$S:41}
A.iM.prototype={
$2(a,b){var s,r,q,p=v.G.Error
p.toString
t.L.a(p)
s=A.d(a)+"\n"
r=b.j(0)
if(!B.a.E(r,"\n"))s+="\nDart stack trace:\n"+r
q=this.a
q.call(q,A.x6(p,[s]))},
$S:27}
A.mZ.prototype={
$1(a){return a.a.altKey},
$S:6}
A.n_.prototype={
$1(a){return a.a.altKey},
$S:6}
A.n0.prototype={
$1(a){return a.a.ctrlKey},
$S:6}
A.n1.prototype={
$1(a){return a.a.ctrlKey},
$S:6}
A.n2.prototype={
$1(a){return a.gbu()},
$S:6}
A.n3.prototype={
$1(a){return a.gbu()},
$S:6}
A.n4.prototype={
$1(a){return a.a.metaKey},
$S:6}
A.n5.prototype={
$1(a){return a.a.metaKey},
$S:6}
A.mD.prototype={
$0(){var s=this.a,r=s.a
return r==null?s.a=this.b.$0():r},
$S(){return this.c.i("0()")}}
A.fx.prototype={
h9(){var s=this
s.dA("keydown",new A.jL(s))
s.dA("keyup",new A.jM(s))},
gcr(){var s,r,q,p=this,o=p.a
if(o===$){s=$.N().ga_()
r=t.S
q=s===B.q||s===B.o
s=A.un(s)
p.a!==$&&A.Y()
o=p.a=new A.jP(p.giv(),q,s,A.i(r,r),A.i(r,t.ge))}return o},
dA(a,b){var s=A.aK(new A.jN(b))
this.b.l(0,a,s)
v.G.window.addEventListener(a,s,!0)},
iw(a){var s={}
s.a=null
$.ab().kk(a,new A.jO(s))
s=s.a
s.toString
return s}}
A.jL.prototype={
$1(a){var s
this.a.gcr().f_(new A.aZ(a))
s=$.fP
if(s!=null)s.f0(a)},
$S:1}
A.jM.prototype={
$1(a){var s
this.a.gcr().f_(new A.aZ(a))
s=$.fP
if(s!=null)s.f0(a)},
$S:1}
A.jN.prototype={
$1(a){var s=$.Z
if((s==null?$.Z=A.aY():s).d8(a))this.a.$1(a)},
$S:1}
A.jO.prototype={
$1(a){this.a.a=!1},
$S:12}
A.aZ.prototype={
gbu(){var s=this.a.shiftKey
return s==null?!1:s}}
A.jP.prototype={
ej(a,b,c){var s,r={}
r.a=!1
s=t.H
A.uc(a,s).ai(new A.jV(r,this,c,b),s)
return new A.jW(r)},
j4(a,b,c){var s,r,q,p=this
if(!(p.b&&B.c.cQ($.ta(),p.f.geQ())))return
s=p.ej(B.Y,new A.jX(c,a,b),new A.jY(p,a))
r=p.r
q=r.C(0,a)
if(q!=null)q.$0()
r.l(0,a,s)},
i3(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e=a.a,d=e.timeStamp
d.toString
s=A.p2(d)
d=e.key
d.toString
r=e.code
r.toString
q=A.um(r)
p=!(d.length>1&&d.charCodeAt(0)<127&&d.charCodeAt(1)<127)
o=A.w0(new A.jR(g,d,a,p,q),t.S)
if(e.type!=="keydown")if(g.b){r=e.code
r.toString
r=r==="CapsLock"
n=r}else n=!1
else n=!0
if(g.b){r=e.code
r.toString
r=r==="CapsLock"}else r=!1
if(r){g.ej(B.y,new A.jS(s,q,o),new A.jT(g,q))
m=B.m}else if(n){r=g.f
if(r.h(0,q)!=null){l=e.repeat
if(l===!0)m=B.aM
else{l=g.d
l.toString
k=r.h(0,q)
k.toString
l.$1(new A.aq(B.j,q,k,f,!0))
r.C(0,q)
m=B.m}}else m=B.m}else{if(g.f.h(0,q)==null){e.preventDefault()
return}m=B.j}r=g.f
j=r.h(0,q)
i=f
switch(m.a){case 0:i=o.$0()
break
case 1:break
case 2:i=j
break}l=i==null
if(l)r.C(0,q)
else r.l(0,q,i)
$.td().J(0,new A.jU(g,o,a,s))
if(p)if(!l)g.j4(q,o.$0(),s)
else{r=g.r.C(0,q)
if(r!=null)r.$0()}if(p)h=d
else h=f
d=j==null?o.$0():j
r=m===B.j?f:h
if(g.d.$1(new A.aq(m,q,d,r,!1)))e.preventDefault()},
f_(a){var s=this,r={},q=a.a
if(q.key==null||q.code==null)return
r.a=!1
s.d=new A.jZ(r,s)
try{s.i3(a)}finally{if(!r.a)s.d.$1(B.aL)
s.d=null}},
bL(a,b,c,d,e){var s,r=this,q=r.f,p=q.A(a),o=q.A(b),n=p||o,m=d===B.m&&!n,l=d===B.j&&n
if(m){A.p2(e)
r.a.$1(new A.aq(B.m,a,c,null,!0))
q.l(0,a,c)}if(l&&p){s=q.h(0,a)
s.toString
r.eo(e,a,s)}if(l&&o){q=q.h(0,b)
q.toString
r.eo(e,b,q)}},
eo(a,b,c){A.p2(a)
this.a.$1(new A.aq(B.j,b,c,null,!0))
this.f.C(0,b)}}
A.jV.prototype={
$1(a){var s=this,r=s.a.a
if(!r){s.c.$0()
s.b.a.$1(s.d.$0())}},
$S:61}
A.jW.prototype={
$0(){this.a.a=!0},
$S:0}
A.jX.prototype={
$0(){return new A.aq(B.j,this.b,this.c,null,!0)},
$S:32}
A.jY.prototype={
$0(){this.a.f.C(0,this.b)},
$S:0}
A.jR.prototype={
$0(){var s,r,q,p,o,n,m=this,l=m.b,k=B.bs.h(0,l)
if(k!=null)return k
s=m.c
r=s.a
if(B.a2.A(r.key)){l=r.key
l.toString
l=B.a2.h(0,l)
q=l==null?null:l[J.a3(r.location)]
q.toString
return q}if(m.d){p=m.a.c.fL(r.code,r.key,J.a3(r.keyCode))
if(p!=null)return p}if(l==="Dead"){l=r.altKey
o=r.ctrlKey
n=s.gbu()
r=r.metaKey
l=l?1073741824:0
s=o?268435456:0
o=n?536870912:0
r=r?2147483648:0
return m.e+(l+s+o+r)+98784247808}return B.a.gB(l)+98784247808},
$S:72}
A.jS.prototype={
$0(){return new A.aq(B.j,this.b,this.c.$0(),null,!0)},
$S:32}
A.jT.prototype={
$0(){this.a.f.C(0,this.b)},
$S:0}
A.jU.prototype={
$2(a,b){var s,r,q=this
if(J.k(q.b.$0(),a))return
s=q.a
r=s.f
if(r.jz(a)&&!b.$1(q.c))r.a6(0,new A.jQ(s,a,q.d))},
$S:73}
A.jQ.prototype={
$2(a,b){var s=this.b
if(b!==s)return!1
this.a.d.$1(new A.aq(B.j,a,s,null,!0))
return!0},
$S:82}
A.jZ.prototype={
$1(a){this.a.a=!0
return this.b.a.$1(a)},
$S:28}
A.f4.prototype={}
A.fg.prototype={
h6(){var s,r,q,p,o,n,m=this,l=$.py()
l.cO("(prefers-color-scheme: dark)",m.gjg())
l.cO("(prefers-reduced-motion: reduce)",m.gji())
l.cO("(forced-colors: active)",m.gjb())
m.hm()
m.hk()
$.bK.push(m.gbU())
l=m.gdC()
s=m.gek()
r=l.b
if(r.length===0){q=v.G
q.window.addEventListener("focus",l.gdV())
q.window.addEventListener("blur",l.gdD())
q.document.addEventListener("visibilitychange",l.gex())
q=l.d
p=l.c
o=p.d
n=l.giB()
q.push(new A.P(o,A.n(o).i("P<1>")).a5(n))
p=p.e
q.push(new A.P(p,A.n(p).i("P<1>")).a5(n))}r.push(s)
s.$1(l.a)
l=m.gcN()
s=v.G
r=s.document.body
if(r!=null)r.addEventListener("keydown",l.ge2())
r=s.document.body
if(r!=null)r.addEventListener("keyup",l.ge3())
r=l.a.d
l.e=new A.P(r,A.n(r).i("P<1>")).a5(l.gi7())
s=s.document.body
if(s!=null){l=$.Z
s.prepend((l==null?$.Z=A.aY():l).d.a.geB())}l=m.ga0().e
m.a=new A.P(l,A.n(l).i("P<1>")).a5(new A.jc(m))
m.hl()},
O(){var s=this,r=$.py(),q=r.a,p=A.n(q).i("U<1>"),o=A.aQ(new A.U(q,p),p.i("f.E"))
B.c.J(o,r.ghf())
r=s.k4
if(r!=null)r.disconnect()
s.k4=null
r=s.ok
if(r!=null)r.remove()
s.ok=null
r=s.k1
if(r!=null)r.b.removeEventListener(r.a,r.c)
s.k1=null
r=s.gdC()
q=r.b
B.c.C(q,s.gek())
if(q.length===0)r.jK()
r=s.gcN()
q=v.G
p=q.document.body
if(p!=null)p.removeEventListener("keydown",r.ge2())
q=q.document.body
if(q!=null)q.removeEventListener("keyup",r.ge3())
r=r.e
if(r!=null)r.a2()
r=$.Z;(r==null?$.Z=A.aY():r).d.a.geB().remove()
r=s.a
r===$&&A.K()
r.a2()
r=s.ga0()
q=r.b
p=A.n(q).i("U<1>")
q=A.aQ(new A.U(q,p),p.i("f.E"))
B.c.J(q,r.gjT())
r.d.D()
r.e.D()},
ga0(){var s,r=this.r
if(r===$){s=t.S
r=this.r=new A.fi(this,A.i(s,t.R),A.i(s,t.m),A.cN(!0,s),A.cN(!0,s))}return r},
gdC(){var s,r,q,p=this,o=p.w
if(o===$){s=p.ga0()
r=A.c([],t.au)
q=A.c([],t.bx)
p.w!==$&&A.Y()
o=p.w=new A.h8(s,r,B.v,q)}return o},
d4(){},
gcN(){var s,r=this,q=r.z
if(q===$){s=r.ga0()
r.z!==$&&A.Y()
q=r.z=new A.h0(s,r.gkl(),B.ad)}return q},
km(a){A.eM(null,null,a)},
kk(a,b){b.$1(!1)},
c_(a,b,c){var s
if(a==="dev.flutter/channel-buffers")try{s=$.pv()
b.toString
s.ke(b)}finally{c.$1(null)}else $.pv().kF(a,b,c)},
hk(){var s=this
if(s.k1!=null)return
s.c=s.c.eR(A.oy())
s.k1=A.pS(v.G.window,"languagechange",A.ag(new A.j8(s)))},
jk(a){var s=this.c
if(s.e!==a){this.c=s.jt(a)
return!0}return!1},
je(a){var s=this.c
if(s.x!=a){this.c=s.jr(a)
return!0}return!1},
jd(a){var s=this.c
if(s.y!=a){this.c=s.jq(a)
return!0}return!1},
jl(a){var s=this.c
if(s.z!=a){this.c=s.ju(a)
return!0}return!1},
jf(a){var s=this.c
if(s.Q!=a){this.c=s.js(a)
return!0}return!1},
hm(){var s,r,q=this,p="9999px",o=v.G,n=A.ac(o.document,"p")
q.ok=n
n.textContent="flutter typography measurement"
n=q.ok
n.toString
s=A.a0("true")
s.toString
n.setAttribute("aria-hidden",s)
s=q.ok.style
A.w(s,"position","fixed")
A.w(s,"bottom","100%")
A.w(s,"visibility","hidden")
A.w(s,"opacity","0")
A.w(s,"pointer-events","none")
A.w(s,"width","auto")
A.w(s,"height","auto")
A.w(s,"white-space","nowrap")
A.w(s,"line-height",p)
A.w(s,"letter-spacing",p)
A.w(s,"word-spacing",p)
A.w(s,"margin","0px 0px 9999px 0px")
o=o.document.body
o.toString
s=q.ok
s.toString
o.append(s)
s=q.ok
s.toString
s=A.ph(s)
r=s==null?null:s
o=A.rv(new A.ja(q,9999/(r==null?16:r)))
q.k4=o
n=q.ok
n.toString
o.observe(n)},
j_(a){this.c_("flutter/lifecycle",J.pB(B.k.gaE(B.C.aV(a.S()))),new A.jb())},
jh(a){var s=null,r=a?B.aj:B.P,q=this.c
if(q.d!==r){this.c=q.jF(r)
A.bs(s,s)
A.bs(s,s)}},
jc(a){var s,r,q=null
$.pU=a
s=this.c
r=s.a
if((r.a&32)!==0!==a){this.c=s.cU(r.jE(a))
A.bs(q,q)
A.bs(q,q)}},
jj(a){var s=null,r=this.c,q=r.a
if((q.a&16)!==0!==a){this.c=r.cU(q.jH(a,a))
A.bs(s,s)
A.bs(s,s)}},
hl(){var s=A.ag(new A.j9(this))
v.G.document.addEventListener("click",s,!0)},
hY(a){var s,r,q=a.target
while(q!=null){s=A.c1(q,"Element")
if(s){r=q.getAttribute("id")
if(r!=null&&B.a.E(r,"flt-semantic-node-"))if(this.e5(q))if(A.fO(B.a.R(r,18),null)!=null)return new A.kf(q)}q=q.parentNode}return null},
hX(a){var s,r=a.tabIndex
if(r!=null&&r>=0)return a
this.en(a)
s=a.querySelector('[tabindex]:not([tabindex="-1"])')
if(s!=null)return s
return this.hW(a)},
en(a){var s,r,q,p=a.getAttribute("id")
if(p==null||!B.a.E(p,"flt-semantic-node-"))return!1
s=A.fO(B.a.R(p,18),null)
if(s==null)return!1
r=t.c3.a($.ab().ga0().b.h(0,0))
q=r==null?null:r.gdm().e
if(q==null)return!1
q.h(0,s)
return!1},
hW(a){var s,r,q=a.querySelectorAll('[id^="flt-semantic-node-"]')
for(s=new A.cf(q,t.cl);s.m();){r=A.aa(q.item(s.b))
this.en(r)}return null},
ig(a){var s,r,q=A.c1(a,"MouseEvent")
if(!q)return!1
s=a.clientX
r=a.clientY
if(s<=2&&r<=2&&s>=0&&r>=0)return!0
if(this.ie(a,s,r))return!0
return!1},
ie(a,b,c){var s
if(b!==B.d.fn(b)||c!==B.d.fn(c))return!1
s=a.target
if(s==null)return!1
return this.e5(s)},
e5(a){var s=a.getAttribute("role"),r=a.tagName.toLowerCase()
return r==="button"||s==="button"||r==="a"||s==="link"||s==="tab"}}
A.jc.prototype={
$1(a){this.a.d4()},
$S:7}
A.j8.prototype={
$1(a){var s=this.a
s.c=s.c.eR(A.oy())
A.bs(null,null)},
$S:1}
A.ja.prototype={
$2(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e=A.ry(),d=this.a,c=d.ok
c.toString
s=v.G
r=A.hN(A.di(s.window,c).getPropertyValue("line-height"))
if(r==null)r=f
c=d.ok
c.toString
q=A.ph(c)
if(q==null)q=f
p=q!=null&&r!=null&&r!==9999?r/q:f
c=d.ok
c.toString
o=A.hN(A.di(s.window,c).getPropertyValue("word-spacing"))
if(o==null)o=f
c=d.ok
c.toString
n=A.hN(A.di(s.window,c).getPropertyValue("letter-spacing"))
if(n==null)n=f
c=d.ok
c.toString
m=A.hN(A.di(s.window,c).getPropertyValue("margin-bottom"))
if(m==null)m=f
l=d.jk(e)
k=d.je(p===this.b?f:p)
j=d.jd(n===9999?f:n)
i=d.jl(o===9999?f:o)
h=d.jf(m===9999?f:m)
g=k||j||i||h
if(!l&&!g)return
A.bs(f,f)
if(l)A.bs(f,f)
if(g)d.d4()},
$S:30}
A.jb.prototype={
$1(a){},
$S:13}
A.j9.prototype={
$1(a){var s,r,q,p,o=this.a
if(!o.ig(a))return
s=o.hY(a)
if(s!=null){r=s.a
q=v.G.document.activeElement
if(q!=null)r=q===r||r.contains(q)
else r=!1
r=!r}else r=!1
if(r){p=o.hX(s.a)
if(p!=null)p.focus($.pj())}},
$S:1}
A.dM.prototype={
bh(a,b,c,d,e){var s=this,r=d==null?s.e:d,q=J.k(b,B.f)?s.x:A.hE(b),p=J.k(a,B.f)?s.y:A.hE(a),o=J.k(e,B.f)?s.z:A.hE(e),n=J.k(c,B.f)?s.Q:A.hE(c)
return new A.dM(s.a,!1,s.c,s.d,r,s.f,s.r,s.w,q,p,o,n)},
js(a){return this.bh(B.f,B.f,a,null,B.f)},
ju(a){return this.bh(B.f,B.f,B.f,null,a)},
jq(a){return this.bh(a,B.f,B.f,null,B.f)},
jr(a){return this.bh(B.f,a,B.f,null,B.f)},
jt(a){return this.bh(B.f,B.f,B.f,a,B.f)},
bS(a,b,c,d){var s=this,r=a==null?s.a:a,q=d==null?s.c:d,p=c==null?s.d:c,o=b==null?s.f:b
return new A.dM(r,!1,q,p,s.e,o,s.r,s.w,s.x,s.y,s.z,s.Q)},
cU(a){return this.bS(a,null,null,null)},
jF(a){return this.bS(null,null,a,null)},
jG(a){return this.bS(null,null,null,a)},
eR(a){return this.bS(null,a,null,null)}}
A.kf.prototype={}
A.i5.prototype={
b_(a){var s,r,q
if(a!==this.a){this.a=a
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.M)(s),++q)s[q].$1(a)}}}
A.h8.prototype={
jK(){var s,r,q=this,p=v.G
p.window.removeEventListener("focus",q.gdV())
p.window.removeEventListener("blur",q.gdD())
p.document.removeEventListener("visibilitychange",q.gex())
for(p=q.d,s=p.length,r=0;r<p.length;p.length===s||(0,A.M)(p),++r)p[r].a2()
B.c.I(p)},
gdV(){var s,r=this,q=r.e
if(q===$){s=A.ag(new A.lq(r))
r.e!==$&&A.Y()
r.e=s
q=s}return q},
gdD(){var s,r=this,q=r.f
if(q===$){s=A.ag(new A.lp(r))
r.f!==$&&A.Y()
r.f=s
q=s}return q},
gex(){var s,r=this,q=r.r
if(q===$){s=A.ag(new A.lr(r))
r.r!==$&&A.Y()
r.r=s
q=s}return q},
iC(a){if(this.c.b.a===0)this.b_(B.af)
else this.b_(B.v)}}
A.lq.prototype={
$1(a){this.a.b_(B.v)},
$S:1}
A.lp.prototype={
$1(a){this.a.b_(B.ag)},
$S:1}
A.lr.prototype={
$1(a){var s=v.G
if(J.k(s.document.visibilityState,"visible"))this.a.b_(B.v)
else if(J.k(s.document.visibilityState,"hidden"))this.a.b_(B.ah)},
$S:1}
A.fA.prototype={
hG(a){return v.G.window.matchMedia(a)},
cO(a,b){var s=A.aK(new A.k6(b)),r=this.a.aw(a,new A.k7(this,a))
r.a.addEventListener("change",s)
r.b.push(s)
b.$1(r.gkq())},
hg(a){var s,r=this.a.C(0,a)
if(r!=null){s=r.b
B.c.J(s,r.ghd())
B.c.I(s)}}}
A.k6.prototype={
$1(a){var s=a.matches
if(s==null)s=!1
this.a.$1(s)},
$S:4}
A.k7.prototype={
$0(){return new A.cj(this.a.hG(this.b),A.c([],t.bA))},
$S:46}
A.cj.prototype={
gkq(){var s=this.a,r=A.c1(s,"MediaQueryList")
if(!r)return!1
return s.matches},
he(a){this.a.removeEventListener("change",a)}}
A.h0.prototype={
jx(a,b){var s=this.a.b.h(0,a),r=s==null?null:s.gZ().a
switch(b.a){case 1:if(a!==this.ew(v.G.document.activeElement))if(r!=null)r.focus($.pj())
break
case 0:if(r!=null)r.blur()
break}},
gi5(){var s,r=this,q=r.f
if(q===$){s=A.ag(new A.la(r))
r.f!==$&&A.Y()
r.f=s
q=s}return q},
gi6(){var s,r=this,q=r.r
if(q===$){s=A.ag(new A.lb(r))
r.r!==$&&A.Y()
r.r=s
q=s}return q},
ge2(){var s,r=this,q=r.w
if(q===$){s=A.ag(new A.lc(r))
r.w!==$&&A.Y()
r.w=s
q=s}return q},
ge3(){var s,r=this,q=r.x
if(q===$){s=A.ag(new A.ld(r))
r.x!==$&&A.Y()
r.x=s
q=s}return q},
e0(a){var s,r=this,q=r.ew(a),p=r.c
if(q==p)return
if(q==null){p.toString
s=new A.cP(p,B.c9,B.c7)}else s=new A.cP(q,B.ae,r.d)
r.cL(p,!0)
r.cL(q,!1)
r.c=q
r.b.$1(s)},
ew(a){var s=$.ab().ga0().k8(a)
return s==null?null:s.a},
i8(a){var s=this,r=s.a.b.h(0,a),q=r==null?null:r.gZ().a
r=q==null
if(!r)q.addEventListener("focusin",s.gi5())
if(!r)q.addEventListener("focusout",s.gi6())
s.cL(a,!0)},
cL(a,b){var s,r
if(a==null)return
s=this.a.b.h(0,a)
r=s==null?null:s.gZ().a
if(r!=null){s=A.a0(b?0:-1)
s.toString
r.setAttribute("tabindex",s)}}}
A.la.prototype={
$1(a){this.a.e0(a.target)},
$S:1}
A.lb.prototype={
$1(a){var s=v.G
if(s.document.hasFocus()&&!J.k(s.document.activeElement,s.document.body))return
this.a.e0(a.relatedTarget)},
$S:1}
A.lc.prototype={
$1(a){var s=!1
if(A.c1(a,"KeyboardEvent")){s=a.shiftKey
if(s==null)s=!1}if(s)this.a.d=B.c8},
$S:1}
A.ld.prototype={
$1(a){this.a.d=B.ad},
$S:1}
A.fM.prototype={
jV(a){this.e.C(0,a)
this.d.C(0,a)
this.f.C(0,a)},
O(){var s,r,q=this,p=q.e,o=A.n(p).i("U<1>")
o=A.aQ(new A.U(p,o),o.i("f.E"))
B.c.J(o,q.gjU())
q.c=new A.fc(A.i(t.f1,t.B),A.c([],t.E))
q.d.I(0)
p.I(0)
p=q.f
if(p.a>0){p.b=p.c=p.d=p.e=p.f=null
p.a=0
p.cm()}B.c.I(q.w)
B.c.I(q.r)
p=t.gO
p=A.aQ(new A.dZ(q.x.a,p),p.i("f.E"))
o=p.length
s=0
for(;s<p.length;p.length===o||(0,A.M)(p),++s){r=p[s]
r.gjS().O()
r.gjS().gd2().remove()}q.x=new A.f3(A.c([],t.d))
q.y=null}}
A.fc.prototype={}
A.ky.prototype={
kU(){if(this.a==null){var s=A.ag(new A.kz())
this.a=s
v.G.document.addEventListener("touchstart",s)}}}
A.kz.prototype={
$1(a){},
$S:1}
A.kn.prototype={
hE(){if("PointerEvent" in v.G.window){var s=new A.lX(A.i(t.S,t.hd),this,A.c([],t.cR))
s.fR()
return s}throw A.a(A.V("This browser does not support pointer events which are necessary to handle interactions with Flutter Web apps."))}}
A.f0.prototype={
ky(a,b){var s,r,q,p,o=this,n=null,m="pointerup"
if(!$.ab().c.c){b.slice(0)
A.eM(n,n,new A.cI())
return}if(o.c){s=o.a.a
r=s[0]
q=a.timeStamp
q.toString
r.push(new A.em(b,a,A.e1(q)))
if(J.k(a.type,m))if(!J.k(a.target,s[2]))o.dU()}else if(J.k(a.type,"pointerdown")){p=a.target
if(p!=null&&A.c1(p,"Element")&&p.hasAttribute("flt-tappable")){o.c=!0
s=a.target
s.toString
r=A.aT(B.y,o.ghI())
q=a.timeStamp
q.toString
o.a=new A.en([A.c([new A.em(b,a,A.e1(q))],t.cE),!1,s,r])}else{b.slice(0)
A.eM(n,n,new A.cI())}}else{if(J.k(a.type,m)){s=a.timeStamp
s.toString
A.e1(s)}b.slice(0)
A.eM(n,n,new A.cI())}},
hJ(){var s,r,q=this
if(!q.c)return
s=q.a.a
r=s[2]
q.a=new A.en([s[0],!0,r,A.aT(B.aD,q.giz())])},
iA(){if(!this.c)return
this.dU()},
dU(){var s,r,q,p,o=this.a.a
o[3].a2()
s=A.c([],t.I)
for(o=o[0],r=o.length,q=0;q<o.length;o.length===r||(0,A.M)(o),++q){p=o[q]
J.k(p.b.type,"pointerup")
B.c.aR(s,p.a)}s.slice(0)
$.ab()
A.eM(null,null,new A.cI())
this.a=null
this.c=!1}}
A.kp.prototype={
j(a){return"pointers:"+("PointerEvent" in v.G.window)}}
A.fz.prototype={}
A.ln.prototype={
ghq(){return $.rT().gkx()},
O(){var s,r,q,p
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.M)(s),++q){p=s[q]
p.b.removeEventListener(p.a,p.c)}B.c.I(s)},
jp(a,b,c){this.b.push(A.q1(b,new A.lo(c),null,a))},
aK(a,b){return this.ghq().$2(a,b)}}
A.lo.prototype={
$1(a){var s=$.Z
if((s==null?$.Z=A.aY():s).d8(a))this.a.$1(a)},
$S:1}
A.ms.prototype={
gic(){return this.a.b.c instanceof A.fl},
e4(a,b){if(b==null)return!1
return Math.abs(b- -3*a)>1},
ii(a){var s,r,q,p,o,n,m=this
if($.N().ga4()===B.t)return!1
if(m.e4(a.deltaX,a.wheelDeltaX)||m.e4(a.deltaY,a.wheelDeltaY))return!1
if(!(B.d.a7(a.deltaX,120)===0&&B.d.a7(a.deltaY,120)===0)){s=a.wheelDeltaX
if(B.d.a7(s==null?1:s,120)===0){s=a.wheelDeltaY
s=B.d.a7(s==null?1:s,120)===0}else s=!1}else s=!0
if(s){s=a.deltaX
r=m.c
q=r==null
p=q?null:r.deltaX
o=Math.abs(s-(p==null?0:p))
s=a.deltaY
p=q?null:r.deltaY
n=Math.abs(s-(p==null?0:p))
s=!0
if(!q)if(!(o===0&&n===0))s=!(o<20&&n<20)
if(s){if(a.timeStamp!=null)s=(q?null:r.timeStamp)!=null
else s=!1
if(s){s=a.timeStamp
s.toString
r=r.timeStamp
r.toString
if(s-r<50&&m.d)return!0}return!1}}return!0},
hD(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=null
if(c.ii(a)){s=B.J
r=-2}else{s=B.I
r=-1}q=a.deltaX
p=a.deltaY
switch(J.a3(a.deltaMode)){case 1:o=$.qV
if(o==null){o=v.G
n=A.ac(o.document,"div")
m=n.style
A.w(m,"font-size","initial")
A.w(m,"display","none")
o.document.body.append(n)
o=A.di(o.window,n).getPropertyValue("font-size")
if(B.a.t(o,"px"))l=A.uG(A.eO(o,"px",""))
else l=b
n.remove()
o=$.qV=l==null?16:l/4}q*=o
p*=o
break
case 2:o=c.a.b
q*=o.gfh().a
p*=o.gfh().b
break
case 0:if($.N().ga_()===B.q){o=$.aO()
m=o.gW()
q*=m
o=o.gW()
p*=o}break
default:break}k=A.c([],t.I)
o=c.a
m=o.b
j=A.rt(a,m,b)
if($.N().ga_()===B.q){i=o.e
h=i==null
if(h)g=b
else{g=$.pw()
g=i.f.A(g)}if(g!==!0){if(h)i=b
else{h=$.px()
h=i.f.A(h)
i=h}f=i===!0}else f=!0}else f=!1
i=a.ctrlKey&&!f
o=o.d
m=m.a
h=j.a
if(i){i=a.timeStamp
i.toString
i=A.e1(i)
g=$.aO()
e=g.gW()
g=g.gW()
d=a.buttons
d.toString
o.jA(k,J.a3(d),B.r,r,s,h*e,j.b*g,1,1,Math.exp(-p/200),B.bM,i,m)}else{i=a.timeStamp
i.toString
i=A.e1(i)
g=$.aO()
e=g.gW()
g=g.gW()
d=a.buttons
d.toString
o.jC(k,J.a3(d),B.r,r,s,new A.mt(c),h*e,j.b*g,1,1,q,p,B.bL,i,m)}c.c=a
c.d=s===B.J
return k},
i9(a){var s=this,r=$.Z
if(!(r==null?$.Z=A.aY():r).d8(a))return
s.f=s.e=!1
s.aK(a,s.hD(a))
if(A.xu()&&s.gic()){if(!(s.e&&!s.f))a.preventDefault()}else if(!s.e)a.preventDefault()}}
A.mt.prototype={
$1$allowPlatformDefault(a){var s=this.a
if(a)s.e=!0
else s.f=!0},
$0(){return this.$1$allowPlatformDefault(!1)},
$S:49}
A.b3.prototype={
j(a){return A.np(this).j(0)+"(change: "+this.a.j(0)+", buttons: "+this.b+")"}}
A.cS.prototype={
fN(a,b){var s
if(this.a!==0)return this.dj(b)
s=(b===0&&a>-1?A.x9(a):b)&1073741823
this.a=s
return new A.b3(B.bJ,s)},
dj(a){var s=a&1073741823,r=this.a
if(r===0&&s!==0)return new A.b3(B.r,r)
this.a=s
return new A.b3(s===0?B.r:B.B,s)},
di(a){if(this.a!==0&&(a&1073741823)===0){this.a=0
return new A.b3(B.a9,0)}return null},
fO(a){if((a&1073741823)===0){this.a=0
return new A.b3(B.r,0)}return null},
fP(a){var s
if(this.a===0)return null
s=this.a=(a==null?0:a)&1073741823
if(s===0)return new A.b3(B.a9,s)
else return new A.b3(B.B,s)}}
A.lX.prototype={
ct(a){return this.r.aw(a,new A.lZ())},
ei(a){if(J.k(a.pointerType,"touch"))this.r.C(0,a.pointerId)},
ci(a,b,c,d){this.jp(a,b,new A.lY(this,d,c))},
cg(a,b,c){return this.ci(a,b,c,!0)},
fR(){var s=this,r=s.a.b,q=r.gZ().a
s.cg(q,"pointerdown",new A.m0(s))
r=r.c
s.cg(r.gce(),"pointermove",new A.m1(s))
s.ci(q,"pointerleave",new A.m2(s),!1)
s.cg(r.gce(),"pointerup",new A.m3(s))
s.ci(q,"pointercancel",new A.m4(s),!1)
s.b.push(A.q1("wheel",new A.m5(s),!1,q))},
cq(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i=c.pointerType
i.toString
s=this.eb(i)
i=c.tiltX
i.toString
i=J.pA(i)
r=c.tiltY
r.toString
i=i>J.pA(r)?c.tiltX:c.tiltY
i.toString
r=c.timeStamp
r.toString
q=A.e1(r)
p=c.pressure
r=this.a
o=r.b
n=A.rt(c,o,d)
m=e==null?this.aO(c):e
l=$.aO()
k=l.gW()
l=l.gW()
j=p==null?0:p
r.d.jB(a,b.b,b.a,m,s,n.a*k,n.b*l,j,1,B.K,i/180*3.141592653589793,q,o.a)},
b8(a,b,c){return this.cq(a,b,c,null,null)},
hP(a){var s,r
if("getCoalescedEvents" in a){s=a.getCoalescedEvents()
s=B.c.eL(s,t.m)
r=new A.bS(s.a,s.$ti.i("bS<1,h>"))
if(!r.gu(r))return r}return A.c([a],t.O)},
eb(a){var s
A:{if("mouse"===a){s=B.I
break A}if("pen"===a){s=B.aa
break A}if("touch"===a){s=B.H
break A}s=B.ab
break A}return s},
aO(a){var s,r=a.pointerType
r.toString
s=this.eb(r)
A:{if(B.I===s){r=-1
break A}if(B.aa===s||B.bK===s){r=-4
break A}r=B.J===s?A.ao(A.a8("Unreachable")):null
if(B.H===s||B.ab===s){r=a.pointerId
r.toString
r=J.a3(r)
break A}}return r}}
A.lZ.prototype={
$0(){return new A.cS()},
$S:50}
A.lY.prototype={
$1(a){var s,r,q,p,o,n,m,l,k
if(this.b){s=this.a.a.e
if(s!=null){r=a.getModifierState("Alt")
q=a.getModifierState("Control")
p=a.getModifierState("Meta")
o=a.getModifierState("Shift")
n=a.timeStamp
n.toString
m=$.tj()
l=$.tk()
k=$.po()
s.bL(m,l,k,r?B.m:B.j,n)
m=$.pw()
l=$.px()
k=$.pp()
s.bL(m,l,k,q?B.m:B.j,n)
r=$.ps()
m=$.pt()
l=$.pq()
s.bL(r,m,l,p?B.m:B.j,n)
r=$.tl()
q=$.tm()
m=$.pr()
s.bL(r,q,m,o?B.m:B.j,n)}}this.c.$1(a)},
$S:1}
A.m0.prototype={
$1(a){var s,r,q=this.a,p=q.aO(a),o=A.c([],t.I),n=q.ct(p),m=a.buttons
m.toString
s=n.di(J.a3(m))
if(s!=null)q.b8(o,s,a)
m=J.a3(a.button)
r=a.buttons
r.toString
q.b8(o,n.fN(m,J.a3(r)),a)
q.aK(a,o)
if(J.k(a.target,q.a.b.gZ().a)){a.preventDefault()
A.aT(B.y,new A.m_(q))}},
$S:4}
A.m_.prototype={
$0(){$.ab().gcN().jx(this.a.a.b.a,B.ae)},
$S:0}
A.m1.prototype={
$1(a){var s,r,q,p,o=this.a,n=o.aO(a),m=o.ct(n),l=A.c([],t.I)
for(s=J.ah(o.hP(a));s.m();){r=s.gn()
q=r.buttons
q.toString
p=m.di(J.a3(q))
if(p!=null)o.cq(l,p,r,a.target,n)
q=r.buttons
q.toString
o.cq(l,m.dj(J.a3(q)),r,a.target,n)}o.aK(a,l)},
$S:4}
A.m2.prototype={
$1(a){var s,r=this.a,q=r.ct(r.aO(a)),p=A.c([],t.I),o=a.buttons
o.toString
s=q.fO(J.a3(o))
if(s!=null){r.b8(p,s,a)
r.aK(a,p)}},
$S:4}
A.m3.prototype={
$1(a){var s,r,q,p=this.a,o=p.aO(a),n=p.r
if(n.A(o)){s=A.c([],t.I)
n=n.h(0,o)
n.toString
r=a.buttons
q=n.fP(r==null?null:J.a3(r))
p.ei(a)
if(q!=null){p.b8(s,q,a)
p.aK(a,s)}}},
$S:4}
A.m4.prototype={
$1(a){var s,r=this.a,q=r.aO(a),p=r.r
if(p.A(q)){s=A.c([],t.I)
p.h(0,q).a=0
r.ei(a)
r.b8(s,new A.b3(B.a8,0),a)
r.aK(a,s)}},
$S:4}
A.m5.prototype={
$1(a){this.a.i9(a)},
$S:1}
A.cV.prototype={}
A.lL.prototype={
bV(a,b,c){return this.a.aw(a,new A.lM(b,c))}}
A.lM.prototype={
$0(){return new A.cV(this.a,this.b)},
$S:39}
A.ko.prototype={
dX(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1){var s,r=$.b6().a.h(0,c),q=r.b,p=r.c
r.b=j
r.c=k
s=r.a
if(s==null)s=0
return A.q4(a,b,c,d,e,f,!1,h,i,j-q,k-p,j,k,l,s,m,n,o,a0,a1,a2,a3,a4,a5,a6,a7,a8,!1,a9,b0,b1)},
aN(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6){return this.dX(a,b,c,d,e,f,g,null,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6)},
cA(a,b,c){var s=$.b6().a.h(0,a)
return s.b!==b||s.c!==c},
ap(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9){var s,r=$.b6().a.h(0,c),q=r.b,p=r.c
r.b=i
r.c=j
s=r.a
if(s==null)s=0
return A.q4(a,b,c,d,e,f,!1,null,h,i-q,j-p,i,j,k,s,l,m,n,o,a0,a1,a2,a3,a4,a5,B.K,a6,!0,a7,a8,a9)},
cT(a,b,c,d,e,f,g,h,i,j,k,l,m,a0,a1,a2,a3){var s,r,q,p,o,n=this
if(a0===B.K)switch(c.a){case 1:$.b6().bV(d,g,h)
a.push(n.aN(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
break
case 3:s=$.b6()
r=s.a.A(d)
s.bV(d,g,h)
if(!r)a.push(n.ap(b,B.G,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.aN(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
s.b=b
break
case 4:s=$.b6()
r=s.a.A(d)
s.bV(d,g,h).a=$.qE=$.qE+1
if(!r)a.push(n.ap(b,B.G,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
if(n.cA(d,g,h))a.push(n.ap(0,B.r,d,0,0,e,!1,0,g,h,0,0,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.aN(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
s.b=b
break
case 5:a.push(n.aN(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
$.b6().b=b
break
case 6:case 0:s=$.b6()
q=s.a
p=q.h(0,d)
p.toString
if(c===B.a8){g=p.b
h=p.c}if(n.cA(d,g,h))a.push(n.ap(s.b,B.B,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.aN(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
if(e===B.H){a.push(n.ap(0,B.bI,d,0,0,e,!1,0,g,h,0,0,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
q.C(0,d)}break
case 2:s=$.b6().a
o=s.h(0,d)
a.push(n.aN(b,c,d,0,0,e,!1,0,o.b,o.c,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
s.C(0,d)
break
case 7:case 8:case 9:break}else switch(a0.a){case 1:case 2:case 3:s=$.b6()
r=s.a.A(d)
s.bV(d,g,h)
if(!r)a.push(n.ap(b,B.G,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
if(n.cA(d,g,h))if(b!==0)a.push(n.ap(b,B.B,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
else a.push(n.ap(b,B.r,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.dX(b,c,d,0,0,e,!1,f,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
break
case 0:break
case 4:break}},
jA(a,b,c,d,e,f,g,h,i,j,k,l,m){return this.cT(a,b,c,d,e,null,f,g,h,i,j,0,0,k,0,l,m)},
jC(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o){return this.cT(a,b,c,d,e,f,g,h,i,j,1,k,l,m,0,n,o)},
jB(a,b,c,d,e,f,g,h,i,j,k,l,m){return this.cT(a,b,c,d,e,null,f,g,h,i,1,0,0,j,k,l,m)}}
A.oN.prototype={}
A.kt.prototype={
ha(a){$.bK.push(new A.ku(this))},
O(){var s,r
for(s=this.a,r=new A.cA(s,s.r,s.e);r.m();)s.h(0,r.d).a2()
s.I(0)
$.fP=null},
f0(a){var s,r,q,p,o,n=this,m=A.c1(a,"KeyboardEvent")
if(!m)return
s=new A.aZ(a)
m=a.code
m.toString
if(a.type==="keydown"&&a.key==="Tab"&&a.isComposing)return
r=a.key
r.toString
if(!(r==="Meta"||r==="Shift"||r==="Alt"||r==="Control")&&n.c){r=n.a
q=r.h(0,m)
if(q!=null)q.a2()
if(a.type==="keydown")q=a.ctrlKey||s.gbu()||a.altKey||a.metaKey
else q=!1
if(q)r.l(0,m,A.aT(B.Y,new A.kv(n,m,s)))
else r.C(0,m)}p=a.getModifierState("Shift")?1:0
if(a.getModifierState("Alt")||a.getModifierState("AltGraph"))p|=2
if(a.getModifierState("Control"))p|=4
if(a.getModifierState("Meta"))p|=8
n.b=p
if(a.type==="keydown")if(a.key==="CapsLock")n.b=p|32
else if(a.code==="NumLock")n.b=p|16
else if(a.key==="ScrollLock")n.b=p|64
else if(a.key==="Meta"&&$.N().ga_()===B.A)n.b|=8
else if(a.code==="MetaLeft"&&a.key==="Process")n.b|=8
o=A.ai(["type",a.type,"keymap","web","code",a.code,"key",a.key,"location",J.a3(a.location),"metaState",n.b,"keyCode",J.a3(a.keyCode)],t.N,t.z)
$.ab().c_("flutter/keyevent",B.u.cX(o),new A.kw(s))}}
A.ku.prototype={
$0(){this.a.O()},
$S:0}
A.kv.prototype={
$0(){var s,r,q=this.a
q.a.C(0,this.b)
s=this.c.a
r=A.ai(["type","keyup","keymap","web","code",s.code,"key",s.key,"location",J.a3(s.location),"metaState",q.b,"keyCode",J.a3(s.keyCode)],t.N,t.z)
$.ab().c_("flutter/keyevent",B.u.cX(r),A.wc())},
$S:0}
A.kw.prototype={
$1(a){var s
if(a==null)return
if(A.mw(t.a.a(B.u.eU(a)).h(0,"handled"))){s=this.a.a
s.preventDefault()
s.stopPropagation()}},
$S:13}
A.dP.prototype={
aZ(){this.j2()},
j2(){var s,r,q,p,o,n=this,m=$.ab(),l=m.ga0()
for(s=l.b,s=new A.cB(s,s.r,s.e),r=n.d;s.m();){q=s.d.a
p=m.ga0().b.h(0,q)
q=p.a
o=n.a
o===$&&A.K()
r.l(0,q,o.cW(p))}m=l.d
new A.P(m,A.n(m).i("P<1>")).a5(n.giD())
m=l.e
new A.P(m,A.n(m).i("P<1>")).a5(n.giF())},
iE(a){var s=$.ab().ga0().b.h(0,a),r=s.a,q=this.a
q===$&&A.K()
this.d.l(0,r,q.cW(s))},
iG(a){var s,r,q,p,o,n,m=this.d
if(!m.A(a))return
s=m.C(0,a)
r=s.e
if(r===$){m=A.c([],t.E)
q=t.S
p=t.t
o=A.c([],p)
p=A.c([],p)
n=A.c([],t.d)
s.e!==$&&A.Y()
r=s.e=new A.fM(new A.fc(A.i(t.f1,t.B),m),A.i(q,t.gT),A.i(q,t.bG),A.dz(q),o,p,new A.f3(n))}r.O()}}
A.eU.prototype={
S(){return"Assertiveness."+this.b}}
A.hT.prototype={}
A.dj.prototype={
j(a){var s=A.c([],t.s),r=this.a
if((r&1)!==0)s.push("accessibleNavigation")
if((r&2)!==0)s.push("invertColors")
if((r&4)!==0)s.push("disableAnimations")
if((r&8)!==0)s.push("boldText")
if((r&16)!==0)s.push("reduceMotion")
if((r&32)!==0)s.push("highContrast")
if((r&64)!==0)s.push("onOffSwitchLabels")
if((r&128)!==0)s.push("supportsAnnounce")
if((r&256)!==0)s.push("autoPlayAnimatedImages")
if((r&512)!==0)s.push("autoPlayVideos")
if((r&1024)!==0)s.push("deterministicCursor")
return"AccessibilityFeatures"+A.d(s)},
M(a,b){if(b==null)return!1
if(J.pD(b)!==A.np(this))return!1
return b instanceof A.dj&&b.a===this.a},
gB(a){return B.b.gB(this.a)},
cV(a,b,c,d){var s=this.a
if(a!=null)s|=1
if(b!=null)s=b?s|4:s&4294967291
if(d!=null)s=d?s|16:s&4294967279
if(c!=null)s=c?s|32:s&4294967263
return new A.dj(s)},
jE(a){return this.cV(null,null,a,null)},
jH(a,b){return this.cV(null,a,null,b)},
jD(a){return this.cV(a,null,null,null)}}
A.ds.prototype={
S(){return"GestureMode."+this.b}}
A.jd.prototype={
sdn(a){var s,r,q
if(this.b)return
s=$.ab()
r=s.c
s.c=r.cU(r.a.jD(!0))
A.bs(null,null)
this.b=!0
s=$.ab()
r=this.b
q=s.c
if(r!==q.c)s.c=q.jG(r)},
i0(){var s=this,r=s.r
if(r==null){r=s.r=new A.eS(s.c)
r.d=new A.jh(s)}return r},
d8(a){var s,r,q,p,o,n,m=this
if(B.c.t(B.bo,a.type)){s=m.i0()
s.toString
r=m.c.$0()
q=r.b
p=B.b.a7(q,1000)
o=B.b.V(q-p,1000)
n=r.a
r=r.c
s.sjJ(new A.O(A.dg(n+o+500,p,r),p,r))
if(m.f!==B.Z){m.f=B.Z
m.e8()}}return m.d.a.fT(a)},
e8(){var s,r
for(s=this.w,r=0;!1;++r)s[r].$1(this.f)}}
A.ji.prototype={
$0(){return new A.O(Date.now(),0,!1)},
$S:105}
A.jh.prototype={
$0(){var s=this.a
if(s.f===B.D)return
s.f=B.D
s.e8()},
$S:0}
A.je.prototype={
h7(a,b){$.bK.push(new A.jg(this))},
hV(){var s,r,q,p,o,n,m=this,l=t.fF,k=A.dz(l)
for(r=m.w,q=r.length,p=0;p<r.length;r.length===q||(0,A.M)(r),++p)r[p].l2(new A.jf(m,k))
for(r=A.qy(k,k.r,k.$ti.c),q=m.e,o=r.$ti.c;r.m();){n=r.d
if(n==null)n=o.a(n)
q.C(0,n.gkf())
n.O()}m.w=A.c([],t.o)
m.r=A.i(t.S,l)
try{l=m.x
r=l.length
if(r!==0){for(p=0;p<l.length;l.length===r||(0,A.M)(l),++p){s=l[p]
s.$0()}m.x=A.c([],t.c)}}finally{}},
kO(){var s,r=this,q=r.e,p=A.n(q).i("U<1>"),o=A.aQ(new A.U(q,p),p.i("f.E")),n=o.length
for(s=0;s<n;++s)q.h(0,o[s])
r.hV()
r.c=null
q.I(0)
r.r.I(0)
B.c.I(r.w)
B.c.I(r.x)}}
A.jg.prototype={
$0(){},
$S:0}
A.jf.prototype={
$1(a){this.a.r.h(0,a.gkf())
this.b.v(0,a)
return!0},
$S:53}
A.kD.prototype={}
A.kC.prototype={
fT(a){var s=A.c1(a,"KeyboardEvent")
if(s)if(J.k(a.key,"Tab"))return!0
if(!this.gf7())return!0
else return this.c9(a)},
geB(){var s,r=this,q=r.a
if(q===$){s=r.ec()
r.a!==$&&A.Y()
r.a=s
q=s}return q}}
A.iU.prototype={
gf7(){return this.b!=null},
c9(a){var s,r=this
if(r.b==null)return!0
s=$.Z
if((s==null?$.Z=A.aY():s).b)return!0
if(!B.bS.t(0,a.type))return!0
if(!J.k(a.target,r.b))return!0
s=$.Z;(s==null?$.Z=A.aY():s).sdn(!0)
s=r.b
if(s!=null)s.remove()
r.b=null
return!1},
ec(){var s,r,q=this.b=A.ac(v.G.document,"flt-semantics-placeholder")
q.addEventListener("click",A.ag(new A.iV(this)),!0)
s=A.a0("button")
s.toString
q.setAttribute("role",s)
s=A.a0("polite")
s.toString
q.setAttribute("aria-live",s)
s=A.a0("0")
s.toString
q.setAttribute("tabindex",s)
s=this.b
if(s!=null){r=A.a0("Enable accessibility")
r.toString
s.setAttribute("aria-label",r)}s=q.style
A.w(s,"position","absolute")
A.w(s,"left","-1px")
A.w(s,"top","-1px")
A.w(s,"width","1px")
A.w(s,"height","1px")
return q}}
A.iV.prototype={
$1(a){this.a.c9(a)},
$S:1}
A.ka.prototype={
gf7(){return this.c!=null},
c9(a){var s,r,q,p,o,n,m,l,k,j,i=this
if(i.c==null)return!0
if(i.e){if($.N().ga4()!==B.p||J.k(a.type,"touchend")||J.k(a.type,"pointerup")||J.k(a.type,"click"))i.O()
return!0}s=$.Z
if((s==null?$.Z=A.aY():s).b)return!0
if(++i.d>=20)return i.e=!0
if(!B.bT.t(0,a.type))return!0
if(i.b!=null)return!1
r=A.e4("activationPoint")
switch(a.type){case"click":r.sd0(new A.dh(a.offsetX,a.offsetY))
break
case"touchstart":case"touchend":s=new A.e9(a.changedTouches,t.dO).gT(0)
r.sd0(new A.dh(s.clientX,s.clientY))
break
case"pointerdown":case"pointerup":r.sd0(new A.dh(a.clientX,a.clientY))
break
default:return!0}q=i.c.getBoundingClientRect()
s=q.left
p=q.right
o=q.left
n=q.top
m=q.bottom
l=q.top
k=r.bb().a-(s+(p-o)/2)
j=r.bb().b-(n+(m-l)/2)
if(k*k+j*j<1){i.e=!0
i.b=A.aT(B.aE,new A.kc(i))
return!1}return!0},
ec(){var s,r,q=this.c=A.ac(v.G.document,"flt-semantics-placeholder")
q.addEventListener("click",A.ag(new A.kb(this)),!0)
s=A.a0("button")
s.toString
q.setAttribute("role",s)
s=this.c
if(s!=null){r=A.a0("Enable accessibility")
r.toString
s.setAttribute("aria-label",r)}s=q.style
A.w(s,"position","absolute")
A.w(s,"left","0")
A.w(s,"top","0")
A.w(s,"right","0")
A.w(s,"bottom","0")
return q},
O(){var s=this.c
if(s!=null)s.remove()
this.b=this.c=null}}
A.kc.prototype={
$0(){this.a.O()
var s=$.Z;(s==null?$.Z=A.aY():s).sdn(!0)},
$S:0}
A.kb.prototype={
$1(a){this.a.c9(a)},
$S:1}
A.kE.prototype={}
A.k9.prototype={
j(a){return A.np(this).j(0)+"("+this.a+", "+A.d(this.b)+")"}}
A.km.prototype={
j(a){return"PlatformException("+this.a+", "+A.d(this.b)+", "+A.d(this.c)+")"}}
A.jC.prototype={
cX(a){return J.pB(B.k.gaE(B.C.aV(B.e.jW(a))))},
eU(a){return B.e.aG(B.M.aV(J.os(B.a4.gaE(a))))}}
A.jD.prototype={
jY(a){return B.u.cX(A.ai(["method",a.a,"args",a.b],t.N,t.z))},
jL(a){var s,r,q=null,p=B.u.eU(a)
if(!t.j.b(p))throw A.a(A.W("Expected envelope List, got "+A.d(p),q,q))
s=J.at(p)
if(s.gk(p)===1)return s.h(p,0)
r=!1
if(s.gk(p)===3)if(typeof s.h(p,0)=="string")r=s.h(p,1)==null||typeof s.h(p,1)=="string"
if(r)throw A.a(new A.km(A.aI(s.h(p,0)),A.aJ(s.h(p,1)),s.h(p,2)))
throw A.a(A.W("Invalid envelope: "+A.d(p),q,q))}}
A.iG.prototype={}
A.fm.prototype={}
A.kx.prototype={}
A.iR.prototype={}
A.jy.prototype={}
A.hU.prototype={}
A.jj.prototype={}
A.kV.prototype={
kv(a){$.ab().c_("flutter/textinput",B.R.jY(new A.k9("TextInputClient.onFocusReceived",[a])),new A.kW())}}
A.kW.prototype={
$1(a){if(a==null)return
if(!A.mw(B.R.jL(a)))$.aX().$1("Text input client did not acquire focus after platform focus received.")},
$S:13}
A.fo.prototype={
h8(){var s,r,q,p,o,n,m,l,k,j
if($.N().ga_()===B.o){for(s=$.ab().ga0(),r=s.b,q=new A.cB(r,r.r,r.e),p=A.qY,o=this.ge1(),n=t.H,m=t.m;q.m();){l=r.h(0,q.d.a).gZ()
k=$.x.eI(o,n,m)
if(typeof k=="function")A.ao(A.aw("Attempting to rewrap a JS function.",null))
j=function(a,b){return function(c){return a(b,c,arguments.length)}}(p,k)
j[$.eP()]=k
l.e.addEventListener("focusin",j)}s=s.d
new A.P(s,A.n(s).i("P<1>")).a5(this.ghi())}},
gfX(){var s,r,q,p=this,o=null,n=p.f
if(n===$){s=$.Z
if((s==null?$.Z=A.aY():s).b){s=A.uQ(p)
r=s}else{if($.N().ga_()===B.o)q=new A.jy(p,A.i(t.N,t.i),A.c([],t.V),$,$,$,o,o)
else if($.N().ga_()===B.E)q=new A.hU(p,A.i(t.N,t.i),A.c([],t.V),$,$,$,o,o)
else if($.N().ga4()===B.p)q=new A.kx(p,A.i(t.N,t.i),A.c([],t.V),$,$,$,o,o)
else q=$.N().ga4()===B.t?new A.jj(p,A.i(t.N,t.i),A.c([],t.V),$,$,$,o,o):A.ud(p)
r=q}p.f!==$&&A.Y()
n=p.f=r}return n},
hj(a){$.ab().ga0().b.h(0,a).gZ().e.addEventListener("focusin",A.ag(this.ge1()))},
i4(a){var s,r=a.target
if(r==null)return
if(r.classList.contains("flt-text-editing")){s=this.a;(s===$?this.a=new A.kV():s).kv(null)}}}
A.eV.prototype={
M(a,b){if(b==null)return!1
return b instanceof A.eV&&b.a===this.a&&b.b===this.b},
gB(a){return A.bx(this.a,this.b,B.i,B.i)},
j(a){return"BitmapSize("+this.a+", "+this.b+")"}}
A.iH.prototype={
h5(a,b){var s=this,r=b.a5(new A.iI(s))
s.d=r
r=A.rv(new A.iJ(s))
s.c=r
r.observe(s.b)},
D(){var s,r=this
r.ds()
s=r.c
s===$&&A.K()
s.disconnect()
s=r.d
s===$&&A.K()
if(s!=null)s.a2()
r.e.D()},
gfb(){var s=this.e
return new A.P(s,A.n(s).i("P<1>"))},
eP(){var s=$.aO().gW(),r=this.b
return new A.bi(r.clientWidth*s,r.clientHeight*s)},
eO(a,b){return B.av}}
A.iI.prototype={
$1(a){this.a.e.v(0,null)},
$S:54}
A.iJ.prototype={
$2(a,b){var s,r,q,p
for(s=a.$ti,r=new A.b1(a,a.gk(0),s.i("b1<y.E>")),q=this.a.e,s=s.i("y.E");r.m();){p=r.d
if(p==null)s.a(p)
if(!q.gba())A.ao(q.b6())
q.aQ(null)}},
$S:30}
A.f6.prototype={
D(){}}
A.fk.prototype={
iI(a){this.c.v(0,null)},
D(){this.ds()
var s=this.b
s===$&&A.K()
s.b.removeEventListener(s.a,s.c)
this.c.D()},
gfb(){var s=this.c
return new A.P(s,A.n(s).i("P<1>"))},
eP(){var s,r,q,p=A.e4("windowInnerWidth"),o=A.e4("windowInnerHeight"),n=v.G,m=n.window.visualViewport,l=$.aO().gW()
if(m!=null)if($.N().ga_()===B.o){s=n.document.documentElement.clientWidth
r=n.document.documentElement.clientHeight
p.b=s*l
o.b=r*l}else{n=m.width
n.toString
p.b=n*l
n=m.height
n.toString
o.b=n*l}else{q=n.window.innerWidth
q.toString
p.b=q*l
n=n.window.innerHeight
n.toString
o.b=n*l}return new A.bi(p.bb(),o.bb())},
eO(a,b){var s=$.aO().gW(),r=v.G,q=r.window.visualViewport,p=A.e4("windowInnerHeight")
if(q!=null)if($.N().ga_()===B.o&&!b)p.b=r.document.documentElement.clientHeight*s
else{r=q.height
r.toString
p.b=r*s}else{r=r.window.innerHeight
r.toString
p.b=r*s}p.bb()
return new A.h2()}}
A.f8.prototype={
em(){var s,r=this,q=v.G.window,p=r.b
r.d=q.matchMedia("(resolution: "+A.d(p)+"dppx)")
q=r.d
q===$&&A.K()
p=A.ag(r.git())
s=A.a0(A.ai(["once",!0,"passive",!0],t.N,t.K))
s.toString
q.addEventListener("change",p,s)},
iu(a){var s=this,r=s.a.gW()
s.b=r
s.c.v(0,r)
s.em()}}
A.iZ.prototype={
dq(a){var s=this.r
if(a!==s){if(s!=null)s.remove()
this.r=a
this.d.append(a)}}}
A.iK.prototype={
gce(){var s=this.b
s===$&&A.K()
return s},
eH(a){A.w(a.style,"width","100%")
A.w(a.style,"height","100%")
A.w(a.style,"display","block")
A.w(a.style,"overflow","hidden")
A.w(a.style,"position","relative")
A.w(a.style,"touch-action","none")
this.a.appendChild(a)
$.or()
this.b!==$&&A.oq()
this.b=a},
gd2(){return this.a}}
A.fl.prototype={
gce(){return v.G.window},
eH(a){var s=a.style
A.w(s,"position","absolute")
A.w(s,"top","0")
A.w(s,"right","0")
A.w(s,"bottom","0")
A.w(s,"left","0")
this.a.append(a)
$.or()},
hn(){var s,r,q,p
for(s=v.G,r=s.document.head.querySelectorAll('meta[name="viewport"]'),q=new A.cf(r,t.cl);q.m();)A.aa(r.item(q.b)).remove()
p=A.ac(s.document,"meta")
r=A.a0("")
r.toString
p.setAttribute("flt-viewport",r)
p.name="viewport"
p.content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no"
s.document.head.append(p)
$.or()},
gd2(){return this.a}}
A.fi.prototype={
fk(a,b){var s=a.a
this.b.l(0,s,a)
if(b!=null)this.c.l(0,s,b)
this.d.v(0,s)
return a},
kN(a){return this.fk(a,null)},
eW(a){var s,r=this.b,q=r.h(0,a)
if(q==null)return null
r.C(0,a)
s=this.c.C(0,a)
this.e.v(0,a)
q.O()
return s},
k8(a){var s,r=a==null?null:a.closest("flutter-view[flt-view-id]")
if(r==null)return null
s=r.getAttribute("flt-view-id")
s.toString
return this.b.h(0,A.fO(s,null))}}
A.ju.prototype={}
A.mW.prototype={
$0(){return null},
$S:55}
A.le.prototype={
ah(a){return this.kp(a)},
kp(a0){var s=0,r=A.t(t.x),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a
var $async$ah=A.u(function(a1,a2){if(a1===1)return A.p(a2,r)
for(;;)switch(s){case 0:b=A.c([],t.c8)
for(o=a0.a,n=o.length,m=0;m<o.length;o.length===n||(0,A.M)(o),++m){l=o[m]
for(k=l.b,j=k.length,i=0;i<k.length;k.length===j||(0,A.M)(k),++i)b.push(new A.lf(p,k[i],l).$0())}h=A.c([],t.s)
g=A.i(t.N,t.Y)
a=J
s=3
return A.j(A.oB(b,t.e7),$async$ah)
case 3:o=a.ah(a2)
case 4:if(!o.m()){s=5
break}n=o.gn()
f=n.a
e=null
d=n.b
e=d
c=f
if(e==null)h.push(c)
else g.l(0,c,e)
s=4
break
case 5:q=new A.da()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$ah,r)},
I(a){v.G.document.fonts.clear()},
bF(a,b,c){return this.ij(a,b,c)},
ij(a,b,c){var s=0,r=A.t(t.gX),q,p=2,o=[],n=this,m,l,k,j,i
var $async$bF=A.u(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:p=4
s=7
return A.j(n.bG(a,b,c),$async$bF)
case 7:m=e
v.G.document.fonts.add(m)
p=2
s=6
break
case 4:p=3
i=o.pop()
j=A.Q(i)
if(j instanceof A.ap){l=j
q=l
s=1
break}else{q=new A.dn()
s=1
break}s=6
break
case 3:s=2
break
case 6:q=null
s=1
break
case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bF,r)},
bG(a,b,c){return this.ik(a,b,c)},
ik(a,b,c){var s=0,r=A.t(t.m),q,p=2,o=[],n,m,l,k,j
var $async$bG=A.u(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:p=4
l=$.hG
n=A.xd(a,"url("+l.cd(b)+")",c)
s=7
return A.j(A.u_(n),$async$bG)
case 7:l=e
q=l
s=1
break
p=2
s=6
break
case 4:p=3
j=o.pop()
m=A.Q(j)
$.aX().$1('Error while loading font family "'+a+'":\n'+A.d(m))
l=A.ub(b,m)
throw A.a(l)
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bG,r)}}
A.lf.prototype={
$0(){var s=0,r=A.t(t.e7),q,p=this,o,n,m,l
var $async$$0=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:o=p.b
n=o.a
m=A
l=n
s=3
return A.j(p.a.bF(p.c.a,n,o.b),$async$$0)
case 3:q=new m.aG(l,b)
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$$0,r)},
$S:56}
A.bu.prototype={
dw(a,b,c,d){var s,r,q,p=this,o=p.c,n=p.gZ().a
o.eH(n)
s=$.oE
s=s==null?null:s.gcr()
s=new A.kn(p,new A.ko(),s)
r=$.N().ga4()===B.p&&$.N().ga_()===B.o
if(r){r=$.rS()
s.a=r
r.kU()}s.f=s.hE()
p.z!==$&&A.oq()
p.z=s
s=p.ch.gfb().a5(p.gi1())
p.d!==$&&A.oq()
p.d=s
q=p.r
if(q===$){o=o.gd2()
p.r!==$&&A.Y()
q=p.r=new A.ju(n,o)}$.eQ()
o=A.a0(p.a)
o.toString
q.a.setAttribute("flt-view-id",o)
o=q.b
n=A.a0("canvaskit")
n.toString
o.setAttribute("flt-renderer",n)
n=A.a0("release")
n.toString
o.setAttribute("flt-build-mode",n)
n=A.a0("false")
n.toString
o.setAttribute("spellcheck",n)
$.bK.push(p.gbU())},
O(){var s,r,q=this
if(q.f)return
q.f=!0
s=q.d
s===$&&A.K()
s.a2()
q.ch.D()
s=q.z
s===$&&A.K()
r=s.f
r===$&&A.K()
r.O()
s=s.a
if(s!=null){r=s.a
if(r!=null){v.G.document.removeEventListener("touchstart",r)
s.a=null}}q.gZ().a.remove()
$.eQ()
$.tM.I(0)
q.gdm().kO()},
gZ(){var s,r,q,p,o,n,m,l,k="flutter-view",j=this.y
if(j===$){s=$.aO().gW()
r=v.G
q=A.ac(r.document,k)
p=A.ac(r.document,"flt-glass-pane")
o=A.a0(A.ai(["mode","open","delegatesFocus",!1],t.N,t.z))
o.toString
o=p.attachShadow(o)
n=A.ac(r.document,"flt-scene-host")
m=A.ac(r.document,"flt-text-editing-host")
l=A.ac(r.document,"flt-semantics-host")
q.appendChild(p)
q.appendChild(m)
q.appendChild(l)
o.append(n)
A.qh(k,q,"flt-text-editing-stylesheet",A.aL().gf9())
A.qh("",o,"flt-internals-stylesheet",A.aL().gf9())
o=A.aL().b
r=o==null?null:o.debugShowSemanticsNodes
if(r==null)r=!1
A.w(n.style,"pointer-events","none")
if(r)A.w(n.style,"opacity","0.3")
r=l.style
A.w(r,"position","absolute")
A.w(r,"transform-origin","0 0 0")
A.w(l.style,"transform","scale("+A.d(1/s)+")")
this.y!==$&&A.Y()
j=this.y=new A.iZ(q,n,m,l)}return j},
gdm(){var s,r=this,q=r.as
if(q===$){s=A.u4(r.a,r.gZ().f)
r.as!==$&&A.Y()
r.as=s
q=s}return q},
gfh(){var s=this.at
return s==null?this.at=this.dM():s},
dM(){var s=this.ch.eP()
return s},
i2(a){var s,r=this,q=r.gZ(),p=$.aO().gW()
A.w(q.f.style,"transform","scale("+A.d(1/p)+")")
s=r.dM()
if(!B.ac.t(0,$.N().ga_()))$.pz()
r.at=s
r.hz(!1)
r.b.d4()},
hz(a){this.ch.eO(this.at.b,a)}}
A.hc.prototype={}
A.cw.prototype={
O(){this.fZ()
var s=this.CW
if(s!=null)s.O()}}
A.h2.prototype={}
A.ha.prototype={}
A.hC.prototype={}
A.oC.prototype={}
J.G.prototype={
M(a,b){return a===b},
gB(a){return A.cJ(a)},
j(a){return"Instance of '"+A.fN(a)+"'"},
gK(a){return A.as(A.p4(this))}}
J.ft.prototype={
j(a){return String(a)},
gB(a){return a?519018:218159},
gK(a){return A.as(t.y)},
$iJ:1,
$iD:1}
J.dt.prototype={
M(a,b){return null==b},
j(a){return"null"},
gB(a){return 0},
$iJ:1,
$iE:1}
J.dv.prototype={$ih:1}
J.bw.prototype={
gB(a){return 0},
gK(a){return B.c1},
j(a){return String(a)}}
J.fL.prototype={}
J.bC.prototype={}
J.af.prototype={
j(a){var s=a[$.rN()]
if(s==null)s=a[$.eP()]
if(s==null)return this.h_(a)
return"JavaScript function for "+J.A(s)}}
J.c3.prototype={
gB(a){return 0},
j(a){return String(a)}}
J.c4.prototype={
gB(a){return 0},
j(a){return String(a)}}
J.o.prototype={
eL(a,b){return new A.bS(a,A.aV(a).i("@<1>").G(b).i("bS<1,2>"))},
v(a,b){a.$flags&1&&A.a1(a,29)
a.push(b)},
C(a,b){var s
a.$flags&1&&A.a1(a,"remove",1)
for(s=0;s<a.length;++s)if(J.k(a[s],b)){a.splice(s,1)
return!0}return!1},
a6(a,b){a.$flags&1&&A.a1(a,16)
this.iS(a,b,!0)},
iS(a,b,c){var s,r,q,p=[],o=a.length
for(s=0;s<o;++s){r=a[s]
if(!b.$1(r))p.push(r)
if(a.length!==o)throw A.a(A.T(a))}q=p.length
if(q===o)return
this.sk(a,q)
for(s=0;s<p.length;++s)a[s]=p[s]},
dh(a,b){return new A.aU(a,b,A.aV(a).i("aU<1>"))},
aR(a,b){var s
a.$flags&1&&A.a1(a,"addAll",2)
if(Array.isArray(b)){this.hh(a,b)
return}for(s=J.ah(b);s.m();)a.push(s.gn())},
hh(a,b){var s,r=b.length
if(r===0)return
if(a===b)throw A.a(A.T(a))
for(s=0;s<r;++s)a.push(b[s])},
I(a){a.$flags&1&&A.a1(a,"clear","clear")
a.length=0},
J(a,b){var s,r=a.length
for(s=0;s<r;++s){b.$1(a[s])
if(a.length!==r)throw A.a(A.T(a))}},
ab(a,b,c){return new A.aj(a,b,A.aV(a).i("@<1>").G(c).i("aj<1,2>"))},
ag(a,b){var s,r=A.c6(a.length,"",!1,t.N)
for(s=0;s<a.length;++s)r[s]=A.d(a[s])
return r.join(b)},
fq(a,b){return A.dU(a,0,A.eL(b,"count",t.S),A.aV(a).c)},
a8(a,b){return A.dU(a,b,null,A.aV(a).c)},
ka(a,b,c){var s,r,q=a.length
for(s=b,r=0;r<q;++r){s=c.$2(s,a[r])
if(a.length!==q)throw A.a(A.T(a))}return s},
kb(a,b,c){return this.ka(a,b,c,t.z)},
N(a,b){return a[b]},
gT(a){if(a.length>0)return a[0]
throw A.a(A.b0())},
gd5(a){var s=a.length
if(s>0)return a[s-1]
throw A.a(A.b0())},
b1(a,b,c){a.$flags&1&&A.a1(a,18)
A.bg(b,c,a.length)
a.splice(b,c-b)},
U(a,b,c,d,e){var s,r,q,p,o
a.$flags&2&&A.a1(a,5)
A.bg(b,c,a.length)
s=c-b
if(s===0)return
A.aF(e,"skipCount")
if(t.j.b(d)){r=d
q=e}else{r=J.hS(d,e).de(0,!1)
q=0}p=J.at(r)
if(q+s>p.gk(r))throw A.a(A.pW())
if(q<b)for(o=s-1;o>=0;--o)a[b+o]=p.h(r,q+o)
else for(o=0;o<s;++o)a[b+o]=p.h(r,q+o)},
cQ(a,b){var s,r=a.length
for(s=0;s<r;++s){if(b.$1(a[s]))return!0
if(a.length!==r)throw A.a(A.T(a))}return!1},
t(a,b){var s
for(s=0;s<a.length;++s)if(J.k(a[s],b))return!0
return!1},
gu(a){return a.length===0},
gF(a){return a.length!==0},
j(a){return A.fr(a,"[","]")},
gq(a){return new J.cr(a,a.length,A.aV(a).i("cr<1>"))},
gB(a){return A.cJ(a)},
gk(a){return a.length},
sk(a,b){a.$flags&1&&A.a1(a,"set length","change the length of")
if(b<0)throw A.a(A.a5(b,0,null,"newLength",null))
if(b>a.length)A.aV(a).c.a(null)
a.length=b},
h(a,b){if(!(b>=0&&b<a.length))throw A.a(A.pc(a,b))
return a[b]},
l(a,b,c){a.$flags&2&&A.a1(a)
if(!(b>=0&&b<a.length))throw A.a(A.pc(a,b))
a[b]=c},
gK(a){return A.as(A.aV(a))},
$il:1,
$if:1,
$iv:1}
J.fs.prototype={
kT(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.fN(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.jE.prototype={}
J.cr.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s,r=this,q=r.a,p=q.length
if(r.b!==p)throw A.a(A.M(q))
s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0}}
J.cz.prototype={
eA(a){return Math.abs(a)},
bq(a){var s
if(a>=-2147483648&&a<=2147483647)return a|0
if(isFinite(a)){s=a<0?Math.ceil(a):Math.floor(a)
return s+0}throw A.a(A.V(""+a+".toInt()"))},
eY(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw A.a(A.V(""+a+".floor()"))},
fn(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.a(A.V(""+a+".round()"))},
az(a,b){var s,r
if(b>20)throw A.a(A.a5(b,0,20,"fractionDigits",null))
s=a.toFixed(b)
if(a===0)r=1/a<0
else r=!1
if(r)return"-"+s
return s},
c8(a,b){var s,r,q,p
if(b<2||b>36)throw A.a(A.a5(b,2,36,"radix",null))
s=a.toString(b)
if(s.charCodeAt(s.length-1)!==41)return s
r=/^([\da-z]+)(?:\.([\da-z]+))?\(e\+(\d+)\)$/.exec(s)
if(r==null)A.ao(A.V("Unexpected toString result: "+s))
s=r[1]
q=+r[3]
p=r[2]
if(p!=null){s+=p
q-=p.length}return s+B.a.cf("0",q)},
j(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gB(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
a7(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
return s+b},
h3(a,b){if((a|0)===a)if(b>=1||b<-1)return a/b|0
return this.ep(a,b)},
V(a,b){return(a|0)===a?a/b|0:this.ep(a,b)},
ep(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.a(A.V("Result of truncating division is "+A.d(s)+": "+A.d(a)+" ~/ "+b))},
fS(a,b){if(b<0)throw A.a(A.eK(b))
return b>31?0:a<<b>>>0},
bK(a,b){var s
if(a>0)s=this.el(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
j3(a,b){if(0>b)throw A.a(A.eK(b))
return this.el(a,b)},
el(a,b){return b>31?0:a>>>b},
aJ(a,b){return a>b},
gK(a){return A.as(t.n)},
$iL:1}
J.cy.prototype={
eA(a){return Math.abs(a)},
gK(a){return A.as(t.S)},
$iJ:1,
$ie:1}
J.du.prototype={
gK(a){return A.as(t.i)},
$iJ:1}
J.c2.prototype={
cP(a,b,c){var s=b.length
if(c>s)throw A.a(A.a5(c,0,s,null,null))
return new A.hv(b,a,c)},
eD(a,b){return this.cP(a,b,0)},
k_(a,b){var s=b.length,r=a.length
if(s>r)return!1
return b===this.R(a,r-s)},
fU(a,b){var s
if(typeof b=="string")return A.c(a.split(b),t.s)
else{if(b instanceof A.fu){s=b.e
s=!(s==null?b.e=b.hy():s)}else s=!1
if(s)return A.c(a.split(b.b),t.s)
else return this.hH(a,b)}},
b2(a,b,c,d){var s=A.bg(b,c,a.length)
return A.rJ(a,b,s,d)},
hH(a,b){var s,r,q,p,o,n,m=A.c([],t.s)
for(s=J.tv(b,a),s=s.gq(s),r=0,q=1;s.m();){p=s.gn()
o=p.gdr()
n=p.gcY()
q=n-o
if(q===0&&r===o)continue
m.push(this.p(a,r,o))
r=n}if(r<a.length||q>0)m.push(this.R(a,r))
return m},
P(a,b,c){var s
if(c<0||c>a.length)throw A.a(A.a5(c,0,a.length,null,null))
s=c+b.length
if(s>a.length)return!1
return b===a.substring(c,s)},
E(a,b){return this.P(a,b,0)},
p(a,b,c){return a.substring(b,A.bg(b,c,a.length))},
R(a,b){return this.p(a,b,null)},
a3(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(p.charCodeAt(0)===133){s=J.uj(p,1)
if(s===o)return""}else s=0
r=o-1
q=p.charCodeAt(r)===133?J.uk(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
cf(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.a(B.at)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
b0(a,b,c){var s=b-a.length
if(s<=0)return a
return this.cf(c,s)+a},
aW(a,b,c){var s
if(c<0||c>a.length)throw A.a(A.a5(c,0,a.length,null,null))
s=a.indexOf(b,c)
return s},
bY(a,b){return this.aW(a,b,0)},
t(a,b){return A.y0(a,b,0)},
j(a){return a},
gB(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gK(a){return A.as(t.N)},
gk(a){return a.length},
$iJ:1,
$ib:1}
A.bE.prototype={
gq(a){return new A.eY(J.ah(this.gaa()),A.n(this).i("eY<1,2>"))},
gk(a){return J.a9(this.gaa())},
gu(a){return J.ot(this.gaa())},
gF(a){return J.hR(this.gaa())},
a8(a,b){var s=A.n(this)
return A.iy(J.hS(this.gaa(),b),s.c,s.y[1])},
N(a,b){return A.n(this).y[1].a(J.hP(this.gaa(),b))},
gT(a){return A.n(this).y[1].a(J.hQ(this.gaa()))},
t(a,b){return J.pC(this.gaa(),b)},
j(a){return J.A(this.gaa())}}
A.eY.prototype={
m(){return this.a.m()},
gn(){return this.$ti.y[1].a(this.a.gn())}}
A.bR.prototype={
gaa(){return this.a}}
A.ea.prototype={$il:1}
A.e3.prototype={
h(a,b){return this.$ti.y[1].a(J.a2(this.a,b))},
l(a,b,c){J.d9(this.a,b,this.$ti.c.a(c))},
sk(a,b){J.tC(this.a,b)},
v(a,b){J.eR(this.a,this.$ti.c.a(b))},
a6(a,b){J.tB(this.a,new A.lu(this,b))},
U(a,b,c,d,e){var s=this.$ti
J.tD(this.a,b,c,A.iy(d,s.y[1],s.c),e)},
b3(a,b,c,d){return this.U(0,b,c,d,0)},
b1(a,b,c){J.pE(this.a,b,c)},
$il:1,
$iv:1}
A.lu.prototype={
$1(a){return this.b.$1(this.a.$ti.y[1].a(a))},
$S(){return this.a.$ti.i("D(1)")}}
A.bS.prototype={
gaa(){return this.a}}
A.bT.prototype={
Y(a,b,c){return new A.bT(this.a,this.$ti.i("@<1,2>").G(b).G(c).i("bT<1,2,3,4>"))},
A(a){return this.a.A(a)},
h(a,b){return this.$ti.i("4?").a(this.a.h(0,b))},
l(a,b,c){var s=this.$ti
this.a.l(0,s.c.a(b),s.y[1].a(c))},
C(a,b){return this.$ti.i("4?").a(this.a.C(0,b))},
J(a,b){this.a.J(0,new A.iA(this,b))},
gL(){var s=this.$ti
return A.iy(this.a.gL(),s.c,s.y[2])},
gad(){var s=this.$ti
return A.iy(this.a.gad(),s.y[1],s.y[3])},
gk(a){var s=this.a
return s.gk(s)},
gu(a){var s=this.a
return s.gu(s)},
gF(a){var s=this.a
return s.gF(s)},
gaf(){return this.a.gaf().ab(0,new A.iz(this),this.$ti.i("R<3,4>"))}}
A.iA.prototype={
$2(a,b){var s=this.a.$ti
this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("~(1,2)")}}
A.iz.prototype={
$1(a){var s=this.a.$ti
return new A.R(s.y[2].a(a.a),s.y[3].a(a.b),s.i("R<3,4>"))},
$S(){return this.a.$ti.i("R<3,4>(R<1,2>)")}}
A.bv.prototype={
j(a){return"LateInitializationError: "+this.a}}
A.bV.prototype={
gk(a){return this.a.length},
h(a,b){return this.a.charCodeAt(b)}}
A.nE.prototype={
$0(){return A.oA(null,t.H)},
$S:18}
A.kF.prototype={}
A.l.prototype={}
A.a4.prototype={
gq(a){var s=this
return new A.b1(s,s.gk(s),A.n(s).i("b1<a4.E>"))},
gu(a){return this.gk(this)===0},
gT(a){if(this.gk(this)===0)throw A.a(A.b0())
return this.N(0,0)},
t(a,b){var s,r=this,q=r.gk(r)
for(s=0;s<q;++s){if(J.k(r.N(0,s),b))return!0
if(q!==r.gk(r))throw A.a(A.T(r))}return!1},
ag(a,b){var s,r,q,p=this,o=p.gk(p)
if(b.length!==0){if(o===0)return""
s=A.d(p.N(0,0))
if(o!==p.gk(p))throw A.a(A.T(p))
for(r=s,q=1;q<o;++q){r=r+b+A.d(p.N(0,q))
if(o!==p.gk(p))throw A.a(A.T(p))}return r.charCodeAt(0)==0?r:r}else{for(q=0,r="";q<o;++q){r+=A.d(p.N(0,q))
if(o!==p.gk(p))throw A.a(A.T(p))}return r.charCodeAt(0)==0?r:r}},
ab(a,b,c){return new A.aj(this,b,A.n(this).i("@<a4.E>").G(c).i("aj<1,2>"))},
a8(a,b){return A.dU(this,b,null,A.n(this).i("a4.E"))}}
A.dT.prototype={
ghM(){var s=J.a9(this.a),r=this.c
if(r==null||r>s)return s
return r},
gj5(){var s=J.a9(this.a),r=this.b
if(r>s)return s
return r},
gk(a){var s,r=J.a9(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
N(a,b){var s=this,r=s.gj5()+b
if(b<0||r>=s.ghM())throw A.a(A.fq(b,s.gk(0),s,null,"index"))
return J.hP(s.a,r)},
a8(a,b){var s,r,q=this
A.aF(b,"count")
s=q.b+b
r=q.c
if(r!=null&&s>=r)return new A.bZ(q.$ti.i("bZ<1>"))
return A.dU(q.a,s,r,q.$ti.c)},
de(a,b){var s,r,q,p=this,o=p.b,n=p.a,m=J.at(n),l=m.gk(n),k=p.c
if(k!=null&&k<l)l=k
s=l-o
if(s<=0){n=J.pX(0,p.$ti.c)
return n}r=A.c6(s,m.N(n,o),!1,p.$ti.c)
for(q=1;q<s;++q){r[q]=m.N(n,o+q)
if(m.gk(n)<l)throw A.a(A.T(p))}return r}}
A.b1.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s,r=this,q=r.a,p=J.at(q),o=p.gk(q)
if(r.b!==o)throw A.a(A.T(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.N(q,s);++r.c
return!0}}
A.bb.prototype={
gq(a){return new A.cD(J.ah(this.a),this.b,A.n(this).i("cD<1,2>"))},
gk(a){return J.a9(this.a)},
gu(a){return J.ot(this.a)},
gT(a){return this.b.$1(J.hQ(this.a))},
N(a,b){return this.b.$1(J.hP(this.a,b))}}
A.bY.prototype={$il:1}
A.cD.prototype={
m(){var s=this,r=s.b
if(r.m()){s.a=s.c.$1(r.gn())
return!0}s.a=null
return!1},
gn(){var s=this.a
return s==null?this.$ti.y[1].a(s):s}}
A.aj.prototype={
gk(a){return J.a9(this.a)},
N(a,b){return this.b.$1(J.hP(this.a,b))}}
A.aU.prototype={
gq(a){return new A.h4(J.ah(this.a),this.b)},
ab(a,b,c){return new A.bb(this,b,this.$ti.i("@<1>").G(c).i("bb<1,2>"))}}
A.h4.prototype={
m(){var s,r
for(s=this.a,r=this.b;s.m();)if(r.$1(s.gn()))return!0
return!1},
gn(){return this.a.gn()}}
A.bj.prototype={
a8(a,b){A.i7(b,"count")
A.aF(b,"count")
return new A.bj(this.a,this.b+b,A.n(this).i("bj<1>"))},
gq(a){var s=this.a
return new A.fU(s.gq(s),this.b)}}
A.cv.prototype={
gk(a){var s=this.a,r=s.gk(s)-this.b
if(r>=0)return r
return 0},
a8(a,b){A.i7(b,"count")
A.aF(b,"count")
return new A.cv(this.a,this.b+b,this.$ti)},
$il:1}
A.fU.prototype={
m(){var s,r
for(s=this.a,r=0;r<this.b;++r)s.m()
this.b=0
return s.m()},
gn(){return this.a.gn()}}
A.bZ.prototype={
gq(a){return B.al},
gu(a){return!0},
gk(a){return 0},
gT(a){throw A.a(A.b0())},
N(a,b){throw A.a(A.a5(b,0,0,"index",null))},
t(a,b){return!1},
ab(a,b,c){return new A.bZ(c.i("bZ<0>"))},
a8(a,b){A.aF(b,"count")
return this}}
A.fd.prototype={
m(){return!1},
gn(){throw A.a(A.b0())}}
A.dZ.prototype={
gq(a){return new A.h5(J.ah(this.a),this.$ti.i("h5<1>"))}}
A.h5.prototype={
m(){var s,r
for(s=this.a,r=this.$ti.c;s.m();)if(r.b(s.gn()))return!0
return!1},
gn(){return this.$ti.c.a(this.a.gn())}}
A.dl.prototype={
sk(a,b){throw A.a(A.V("Cannot change the length of a fixed-length list"))},
v(a,b){throw A.a(A.V("Cannot add to a fixed-length list"))},
a6(a,b){throw A.a(A.V("Cannot remove from a fixed-length list"))},
b1(a,b,c){throw A.a(A.V("Cannot remove from a fixed-length list"))}}
A.fY.prototype={
l(a,b,c){throw A.a(A.V("Cannot modify an unmodifiable list"))},
sk(a,b){throw A.a(A.V("Cannot change the length of an unmodifiable list"))},
v(a,b){throw A.a(A.V("Cannot add to an unmodifiable list"))},
a6(a,b){throw A.a(A.V("Cannot remove from an unmodifiable list"))},
U(a,b,c,d,e){throw A.a(A.V("Cannot modify an unmodifiable list"))},
b3(a,b,c,d){return this.U(0,b,c,d,0)},
b1(a,b,c){throw A.a(A.V("Cannot remove from an unmodifiable list"))}}
A.cO.prototype={}
A.eG.prototype={}
A.aG.prototype={$r:"+(1,2)",$s:1}
A.hq.prototype={$r:"+at,met(1,2)",$s:2}
A.bq.prototype={$r:"+nodes,stop(1,2)",$s:4}
A.em.prototype={$r:"+data,event,timeStamp(1,2,3)",$s:5}
A.en.prototype={$r:"+queue,started,target,timer(1,2,3,4)",$s:7}
A.cu.prototype={
Y(a,b,c){var s=A.n(this)
return A.q3(this,s.c,s.y[1],b,c)},
gu(a){return this.gk(this)===0},
gF(a){return this.gk(this)!==0},
j(a){return A.oI(this)},
l(a,b,c){A.pN()},
C(a,b){A.pN()},
gaf(){return new A.cY(this.k0(),A.n(this).i("cY<R<1,2>>"))},
k0(){var s=this
return function(){var r=0,q=1,p=[],o,n,m
return function $async$gaf(a,b,c){if(b===1){p.push(c)
r=q}for(;;)switch(r){case 0:o=s.gL(),o=o.gq(o),n=A.n(s).i("R<1,2>")
case 2:if(!o.m()){r=3
break}m=o.gn()
r=4
return a.b=new A.R(m,s.h(0,m),n),1
case 4:r=2
break
case 3:return 0
case 1:return a.c=p.at(-1),3}}}},
$iz:1}
A.ae.prototype={
gk(a){return this.b.length},
ge6(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
A(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
h(a,b){if(!this.A(b))return null
return this.b[this.a[b]]},
J(a,b){var s,r,q=this.ge6(),p=this.b
for(s=q.length,r=0;r<s;++r)b.$2(q[r],p[r])},
gL(){return new A.ci(this.ge6(),this.$ti.i("ci<1>"))},
gad(){return new A.ci(this.b,this.$ti.i("ci<2>"))}}
A.ci.prototype={
gk(a){return this.a.length},
gu(a){return 0===this.a.length},
gF(a){return 0!==this.a.length},
gq(a){var s=this.a
return new A.bH(s,s.length,this.$ti.i("bH<1>"))}}
A.bH.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s=this,r=s.c
if(r>=s.b){s.d=null
return!1}s.d=s.a[r]
s.c=r+1
return!0}}
A.dq.prototype={
an(){var s=this,r=s.$map
if(r==null){r=new A.c5(s.$ti.i("c5<1,2>"))
A.rx(s.a,r)
s.$map=r}return r},
A(a){return this.an().A(a)},
h(a,b){return this.an().h(0,b)},
J(a,b){this.an().J(0,b)},
gL(){var s=this.an()
return new A.U(s,A.n(s).i("U<1>"))},
gad(){var s=this.an()
return new A.ba(s,A.n(s).i("ba<2>"))},
gk(a){return this.an().a}}
A.de.prototype={
v(a,b){A.tU()}}
A.bW.prototype={
gk(a){return this.b},
gu(a){return this.b===0},
gF(a){return this.b!==0},
gq(a){var s,r=this,q=r.$keys
if(q==null){q=Object.keys(r.a)
r.$keys=q}s=q
return new A.bH(s,s.length,r.$ti.i("bH<1>"))},
t(a,b){if(typeof b!="string")return!1
if("__proto__"===b)return!1
return this.a.hasOwnProperty(b)}}
A.dr.prototype={
gk(a){return this.a.length},
gu(a){return this.a.length===0},
gF(a){return this.a.length!==0},
gq(a){var s=this.a
return new A.bH(s,s.length,this.$ti.i("bH<1>"))},
an(){var s,r,q,p,o=this,n=o.$map
if(n==null){n=new A.c5(o.$ti.i("c5<1,1>"))
for(s=o.a,r=s.length,q=0;q<s.length;s.length===r||(0,A.M)(s),++q){p=s[q]
n.l(0,p,p)}o.$map=n}return n},
t(a,b){return this.an().A(b)}}
A.dQ.prototype={}
A.kY.prototype={
ac(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
if(p==null)return null
s=Object.create(null)
r=q.b
if(r!==-1)s.arguments=p[r+1]
r=q.c
if(r!==-1)s.argumentsExpr=p[r+1]
r=q.d
if(r!==-1)s.expr=p[r+1]
r=q.e
if(r!==-1)s.method=p[r+1]
r=q.f
if(r!==-1)s.receiver=p[r+1]
return s}}
A.dL.prototype={
j(a){return"Null check operator used on a null value"}}
A.fv.prototype={
j(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.fX.prototype={
j(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.kh.prototype={
j(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.dk.prototype={}
A.ep.prototype={
j(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$iaS:1}
A.bU.prototype={
j(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.rK(r==null?"unknown":r)+"'"},
gK(a){var s=A.pa(this)
return A.as(s==null?A.aW(this):s)},
gkY(){return this},
$C:"$1",
$R:1,
$D:null}
A.iE.prototype={$C:"$0",$R:0}
A.iF.prototype={$C:"$2",$R:2}
A.kQ.prototype={}
A.kL.prototype={
j(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.rK(s)+"'"}}
A.db.prototype={
M(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.db))return!1
return this.$_target===b.$_target&&this.a===b.a},
gB(a){return(A.eN(this.a)^A.cJ(this.$_target))>>>0},
j(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.fN(this.a)+"'")}}
A.fT.prototype={
j(a){return"RuntimeError: "+this.a}}
A.aE.prototype={
gk(a){return this.a},
gu(a){return this.a===0},
gF(a){return this.a!==0},
gL(){return new A.U(this,A.n(this).i("U<1>"))},
gad(){return new A.ba(this,A.n(this).i("ba<2>"))},
gaf(){return new A.dy(this,A.n(this).i("dy<1,2>"))},
A(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.kg(a)},
kg(a){var s=this.d
if(s==null)return!1
return this.bl(s[this.bk(a)],a)>=0},
jz(a){return new A.U(this,A.n(this).i("U<1>")).cQ(0,new A.jF(this,a))},
h(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.kh(b)},
kh(a){var s,r,q=this.d
if(q==null)return null
s=q[this.bk(a)]
r=this.bl(s,a)
if(r<0)return null
return s[r].b},
l(a,b,c){var s,r,q=this
if(typeof b=="string"){s=q.b
q.dB(s==null?q.b=q.cD():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=q.c
q.dB(r==null?q.c=q.cD():r,b,c)}else q.kj(b,c)},
kj(a,b){var s,r,q,p=this,o=p.d
if(o==null)o=p.d=p.cD()
s=p.bk(a)
r=o[s]
if(r==null)o[s]=[p.cE(a,b)]
else{q=p.bl(r,a)
if(q>=0)r[q].b=b
else r.push(p.cE(a,b))}},
aw(a,b){var s,r,q=this
if(q.A(a)){s=q.h(0,a)
return s==null?A.n(q).y[1].a(s):s}r=b.$0()
q.l(0,a,r)
return r},
C(a,b){var s=this
if(typeof b=="string")return s.eg(s.b,b)
else if(typeof b=="number"&&(b&0x3fffffff)===b)return s.eg(s.c,b)
else return s.ki(b)},
ki(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=o.bk(a)
r=n[s]
q=o.bl(r,a)
if(q<0)return null
p=r.splice(q,1)[0]
o.eu(p)
if(r.length===0)delete n[s]
return p.b},
I(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.cC()}},
J(a,b){var s=this,r=s.e,q=s.r
while(r!=null){b.$2(r.a,r.b)
if(q!==s.r)throw A.a(A.T(s))
r=r.c}},
dB(a,b,c){var s=a[b]
if(s==null)a[b]=this.cE(b,c)
else s.b=c},
eg(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.eu(s)
delete a[b]
return s.b},
cC(){this.r=this.r+1&1073741823},
cE(a,b){var s,r=this,q=new A.k_(a,b)
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.d=s
r.f=s.c=q}++r.a
r.cC()
return q},
eu(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.cC()},
bk(a){return J.av(a)&1073741823},
bl(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.k(a[r].a,b))return r
return-1},
j(a){return A.oI(this)},
cD(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s}}
A.jF.prototype={
$1(a){return J.k(this.a.h(0,a),this.b)},
$S(){return A.n(this.a).i("D(1)")}}
A.k_.prototype={}
A.U.prototype={
gk(a){return this.a.a},
gu(a){return this.a.a===0},
gq(a){var s=this.a
return new A.cA(s,s.r,s.e)},
t(a,b){return this.a.A(b)}}
A.cA.prototype={
gn(){return this.d},
m(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.a(A.T(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}}}
A.ba.prototype={
gk(a){return this.a.a},
gu(a){return this.a.a===0},
gq(a){var s=this.a
return new A.cB(s,s.r,s.e)}}
A.cB.prototype={
gn(){return this.d},
m(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.a(A.T(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.b
r.c=s.c
return!0}}}
A.dy.prototype={
gk(a){return this.a.a},
gu(a){return this.a.a===0},
gq(a){var s=this.a
return new A.fy(s,s.r,s.e,this.$ti.i("fy<1,2>"))}}
A.fy.prototype={
gn(){var s=this.d
s.toString
return s},
m(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.a(A.T(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.R(s.a,s.b,r.$ti.i("R<1,2>"))
r.c=s.c
return!0}}}
A.c5.prototype={
bk(a){return A.x8(a)&1073741823},
bl(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.k(a[r].a,b))return r
return-1}}
A.nr.prototype={
$1(a){return this.a(a)},
$S:33}
A.ns.prototype={
$2(a,b){return this.a(a,b)},
$S:60}
A.nt.prototype={
$1(a){return this.a(a)},
$S:34}
A.cW.prototype={
gK(a){return A.as(this.e_())},
e_(){return A.xi(this.$r,this.bD())},
j(a){return this.es(!1)},
es(a){var s,r,q,p,o,n=this.hT(),m=this.bD(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
o=m[q]
l=a?l+A.q9(o):l+A.d(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
hT(){var s,r=this.$s
while($.m6.length<=r)$.m6.push(null)
s=$.m6[r]
if(s==null){s=this.hx()
$.m6[r]=s}return s},
hx(){var s,r,q,p=this.$r,o=p.indexOf("("),n=p.substring(1,o),m=p.substring(o),l=m==="()"?0:m.replace(/[^,]/g,"").length+1,k=A.c(new Array(l),t.G)
for(s=0;s<l;++s)k[s]=s
if(n!==""){r=n.split(",")
s=r.length
for(q=l;s>0;){--q;--s
k[q]=r[s]}}return A.oH(k,t.K)}}
A.hn.prototype={
bD(){return[this.a,this.b]},
M(a,b){if(b==null)return!1
return b instanceof A.hn&&this.$s===b.$s&&J.k(this.a,b.a)&&J.k(this.b,b.b)},
gB(a){return A.bx(this.$s,this.a,this.b,B.i)}}
A.ho.prototype={
bD(){return[this.a,this.b,this.c]},
M(a,b){var s=this
if(b==null)return!1
return b instanceof A.ho&&s.$s===b.$s&&J.k(s.a,b.a)&&J.k(s.b,b.b)&&J.k(s.c,b.c)},
gB(a){var s=this
return A.bx(s.$s,s.a,s.b,s.c)}}
A.hp.prototype={
bD(){return this.a},
M(a,b){if(b==null)return!1
return b instanceof A.hp&&this.$s===b.$s&&A.vk(this.a,b.a)},
gB(a){return A.bx(this.$s,A.uB(this.a),B.i,B.i)}}
A.fu.prototype={
j(a){return"RegExp/"+this.a+"/"+this.b.flags},
gis(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.pZ(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
hy(){var s,r=this.a
if(!B.a.t(r,"("))return!1
s=this.b.unicode?"u":""
return new RegExp("(?:)|"+r,s).exec("").length>1},
eX(a){var s=this.b.exec(a)
if(s==null)return null
return new A.eh(s)},
cP(a,b,c){var s=b.length
if(c>s)throw A.a(A.a5(c,0,s,null,null))
return new A.h6(this,b,c)},
eD(a,b){return this.cP(0,b,0)},
hO(a,b){var s,r=this.gis()
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.eh(s)}}
A.eh.prototype={
gdr(){return this.b.index},
gcY(){var s=this.b
return s.index+s[0].length},
$idF:1,
$ifQ:1}
A.h6.prototype={
gq(a){return new A.lg(this.a,this.b,this.c)}}
A.lg.prototype={
gn(){var s=this.d
return s==null?t.cz.a(s):s},
m(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.hO(l,s)
if(p!=null){m.d=p
o=p.gcY()
if(p.b.index===o){s=!1
if(q.b.unicode){q=m.c
n=q+1
if(n<r){r=l.charCodeAt(q)
if(r>=55296&&r<=56319){s=l.charCodeAt(n)
s=s>=56320&&s<=57343}}}o=(s?o+1:o)+1}m.c=o
return!0}}m.b=m.d=null
return!1}}
A.dS.prototype={
gcY(){return this.a+this.c.length},
$idF:1,
gdr(){return this.a}}
A.hv.prototype={
gq(a){return new A.md(this.a,this.b,this.c)},
gT(a){var s=this.b,r=this.a.indexOf(s,this.c)
if(r>=0)return new A.dS(r,s)
throw A.a(A.b0())}}
A.md.prototype={
m(){var s,r,q=this,p=q.c,o=q.b,n=o.length,m=q.a,l=m.length
if(p+n>l){q.d=null
return!1}s=m.indexOf(o,p)
if(s<0){q.c=l+1
q.d=null
return!1}r=s+n
q.d=new A.dS(s,o)
q.c=r===q.c?r+1:r
return!0},
gn(){var s=this.d
s.toString
return s}}
A.lv.prototype={
bb(){var s=this.b
if(s===this)throw A.a(new A.bv("Local '"+this.a+"' has not been initialized."))
return s},
a9(){var s=this.b
if(s===this)throw A.a(A.oF(this.a))
return s},
sd0(a){var s=this
if(s.b!==s)throw A.a(new A.bv("Local '"+s.a+"' has already been initialized."))
s.b=a}}
A.cF.prototype={
gK(a){return B.bV},
bP(a,b,c){A.mF(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
eG(a){return this.bP(a,0,null)},
bO(a,b,c){var s
A.mF(a,b,c)
s=new DataView(a,b)
return s},
eE(a){return this.bO(a,0,null)},
$iJ:1,
$ib8:1}
A.cE.prototype={$icE:1}
A.dI.prototype={
gaE(a){if(((a.$flags|0)&2)!==0)return new A.hz(a.buffer)
else return a.buffer},
ib(a,b,c,d){var s=A.a5(b,0,c,d,null)
throw A.a(s)},
dG(a,b,c,d){if(b>>>0!==b||b>c)this.ib(a,b,c,d)}}
A.hz.prototype={
bP(a,b,c){var s=A.uz(this.a,b,c)
s.$flags=3
return s},
eG(a){return this.bP(0,0,null)},
bO(a,b,c){var s=A.uv(this.a,b,c)
s.$flags=3
return s},
eE(a){return this.bO(0,0,null)},
$ib8:1}
A.dG.prototype={
gK(a){return B.bW},
$iJ:1,
$ieX:1}
A.cG.prototype={
gk(a){return a.length},
j1(a,b,c,d,e){var s,r,q=a.length
this.dG(a,b,q,"start")
this.dG(a,c,q,"end")
if(b>c)throw A.a(A.a5(b,0,c,null,null))
s=c-b
if(e<0)throw A.a(A.aw(e,null))
r=d.length
if(r-e<s)throw A.a(A.az("Not enough elements"))
if(e!==0||r!==s)d=d.subarray(e,e+s)
a.set(d,b)},
$iax:1}
A.dH.prototype={
h(a,b){A.br(b,a,a.length)
return a[b]},
l(a,b,c){a.$flags&2&&A.a1(a)
A.br(b,a,a.length)
a[b]=c},
U(a,b,c,d,e){a.$flags&2&&A.a1(a,5)
this.dt(a,b,c,d,e)},
b3(a,b,c,d){return this.U(a,b,c,d,0)},
$il:1,
$if:1,
$iv:1}
A.ay.prototype={
l(a,b,c){a.$flags&2&&A.a1(a)
A.br(b,a,a.length)
a[b]=c},
U(a,b,c,d,e){a.$flags&2&&A.a1(a,5)
if(t.eB.b(d)){this.j1(a,b,c,d,e)
return}this.dt(a,b,c,d,e)},
b3(a,b,c,d){return this.U(a,b,c,d,0)},
$il:1,
$if:1,
$iv:1}
A.fB.prototype={
gK(a){return B.bX},
$iJ:1,
$ijk:1}
A.fC.prototype={
gK(a){return B.bY},
$iJ:1,
$ijl:1}
A.fD.prototype={
gK(a){return B.bZ},
h(a,b){A.br(b,a,a.length)
return a[b]},
$iJ:1,
$ijz:1}
A.fE.prototype={
gK(a){return B.c_},
h(a,b){A.br(b,a,a.length)
return a[b]},
$iJ:1,
$ijA:1}
A.fF.prototype={
gK(a){return B.c0},
h(a,b){A.br(b,a,a.length)
return a[b]},
$iJ:1,
$ijB:1}
A.dJ.prototype={
gK(a){return B.c3},
h(a,b){A.br(b,a,a.length)
return a[b]},
$iJ:1,
$il_:1}
A.fG.prototype={
gK(a){return B.c4},
h(a,b){A.br(b,a,a.length)
return a[b]},
$iJ:1,
$il0:1}
A.dK.prototype={
gK(a){return B.c5},
gk(a){return a.length},
h(a,b){A.br(b,a,a.length)
return a[b]},
$iJ:1,
$il1:1}
A.bd.prototype={
gK(a){return B.c6},
gk(a){return a.length},
h(a,b){A.br(b,a,a.length)
return a[b]},
b5(a,b,c){return new Uint8Array(a.subarray(b,A.w6(b,c,a.length)))},
$iJ:1,
$ibd:1,
$il2:1}
A.ei.prototype={}
A.ej.prototype={}
A.ek.prototype={}
A.el.prototype={}
A.aR.prototype={
i(a){return A.eA(v.typeUniverse,this,a)},
G(a){return A.qK(v.typeUniverse,this,a)}}
A.he.prototype={}
A.ev.prototype={
j(a){return A.aB(this.a,null)},
$iqn:1}
A.hd.prototype={
j(a){return this.a}}
A.ew.prototype={$ibm:1}
A.mf.prototype={
fj(){var s=this.c
this.c=s+1
return this.a.charCodeAt(s)-$.ti()},
kJ(){var s=this.c
this.c=s+1
return this.a.charCodeAt(s)},
kI(){var s=A.al(this.kJ())
if(s===$.tp())return"Dead"
else return s}}
A.mg.prototype={
$1(a){return new A.R(a.b.charCodeAt(0),a.a,t.F)},
$S:62}
A.dC.prototype={
fL(a,b,c){var s,r,q,p=this.a.h(0,a),o=p==null?null:p.h(0,b)
if(o===255)return c
if(o==null){p=a==null
if((p?"":a).length===0)s=(b==null?"":b).length===0
else s=!1
if(s)return null
p=p?"":a
r=A.xo(p,b==null?"":b)
if(r!=null)return r
q=A.w5(b)
if(q!=null)return q}return o}}
A.li.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:10}
A.lh.prototype={
$1(a){var s,r
this.a.a=a
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:64}
A.lj.prototype={
$0(){this.a.$0()},
$S:19}
A.lk.prototype={
$0(){this.a.$0()},
$S:19}
A.eu.prototype={
hb(a,b){if(self.setTimeout!=null)this.b=self.setTimeout(A.d4(new A.mk(this,b),0),a)
else throw A.a(A.V("`setTimeout()` not found."))},
hc(a,b){if(self.setTimeout!=null)this.b=self.setInterval(A.d4(new A.mj(this,a,Date.now(),b),0),a)
else throw A.a(A.V("Periodic timer."))},
a2(){if(self.setTimeout!=null){var s=this.b
if(s==null)return
if(this.a)self.clearTimeout(s)
else self.clearInterval(s)
this.b=null}else throw A.a(A.V("Canceling a timer."))},
$ikX:1}
A.mk.prototype={
$0(){var s=this.a
s.b=null
s.c=1
this.b.$0()},
$S:0}
A.mj.prototype={
$0(){var s,r=this,q=r.a,p=q.c+1,o=r.b
if(o>0){s=Date.now()-r.c
if(s>(p+1)*o)p=B.b.h3(s,o)}q.c=p
r.d.$1(q)},
$S:19}
A.e_.prototype={
aF(a){var s,r=this
if(a==null)a=r.$ti.c.a(a)
if(!r.b)r.a.aB(a)
else{s=r.a
if(r.$ti.i("I<1>").b(a))s.dF(a)
else s.bA(a)}},
bR(){return this.aF(null)},
cS(a,b){var s=this.a
if(this.b)s.aC(new A.ad(a,b))
else s.bx(new A.ad(a,b))},
$if2:1}
A.mx.prototype={
$1(a){return this.a.$2(0,a)},
$S:20}
A.my.prototype={
$2(a,b){this.a.$2(1,new A.dk(a,b))},
$S:67}
A.nc.prototype={
$2(a,b){this.a(a,b)},
$S:68}
A.hx.prototype={
gn(){return this.b},
iX(a,b){var s,r,q
a=a
b=b
s=this.a
for(;;)try{r=s(this,a,b)
return r}catch(q){b=q
a=1}},
m(){var s,r,q,p,o=this,n=null,m=0
for(;;){s=o.d
if(s!=null)try{if(s.m()){o.b=s.gn()
return!0}else o.d=null}catch(r){n=r
m=1
o.d=null}q=o.iX(m,n)
if(1===q)return!0
if(0===q){o.b=null
p=o.e
if(p==null||p.length===0){o.a=A.qF
return!1}o.a=p.pop()
m=0
n=null
continue}if(2===q){m=0
n=null
continue}if(3===q){n=o.c
o.c=null
p=o.e
if(p==null||p.length===0){o.b=null
o.a=A.qF
throw n
return!1}o.a=p.pop()
m=1
continue}throw A.a(A.az("sync*"))}return!1},
l3(a){var s,r,q=this
if(a instanceof A.cY){s=a.a()
r=q.e
if(r==null)r=q.e=[]
r.push(q.a)
q.a=s
return 2}else{q.d=J.ah(a)
return 2}}}
A.cY.prototype={
gq(a){return new A.hx(this.a())}}
A.ad.prototype={
j(a){return A.d(this.a)},
$iH:1,
gb4(){return this.b}}
A.P.prototype={}
A.cR.prototype={
cF(){},
cG(){}}
A.cd.prototype={
gba(){return this.c<4},
eh(a){var s=a.CW,r=a.ch
if(s==null)this.d=r
else s.ch=r
if(r==null)this.e=s
else r.CW=s
a.CW=a
a.ch=a},
j7(a,b,c,d){var s,r,q,p,o,n,m=this
if((m.c&4)!==0){s=new A.cT($.x)
A.rI(s.gix())
if(c!=null)s.c=c
return s}s=$.x
r=d?1:0
q=b!=null?32:0
A.v8(s,b)
p=c==null?A.x4():c
o=new A.cR(m,a,p,s,r|q,A.n(m).i("cR<1>"))
o.CW=o
o.ch=o
o.ay=m.c&1
n=m.e
m.e=o
o.ch=null
o.CW=n
if(n==null)m.d=o
else n.ch=o
if(m.d===o)A.rm(m.a)
return o},
iP(a){var s,r=this
A.n(r).i("cR<1>").a(a)
if(a.ch===a)return null
s=a.ay
if((s&2)!==0)a.ay=s|4
else{r.eh(a)
if((r.c&2)===0&&r.d==null)r.cj()}return null},
b6(){if((this.c&4)!==0)return new A.bk("Cannot add new events after calling close")
return new A.bk("Cannot add new events while doing an addStream")},
v(a,b){if(!this.gba())throw A.a(this.b6())
this.aQ(b)},
D(){var s,r,q=this
if((q.c&4)!==0){s=q.r
s.toString
return s}if(!q.gba())throw A.a(q.b6())
q.c|=4
r=q.r
if(r==null)r=q.r=new A.C($.x,t.D)
q.be()
return r},
dW(a){var s,r,q,p=this,o=p.c
if((o&2)!==0)throw A.a(A.az(u.o))
s=p.d
if(s==null)return
r=o&1
p.c=o^3
while(s!=null){o=s.ay
if((o&1)===r){s.ay=o|2
a.$1(s)
o=s.ay^=1
q=s.ch
if((o&4)!==0)p.eh(s)
s.ay&=4294967293
s=q}else s=s.ch}p.c&=4294967293
if(p.d==null)p.cj()},
cj(){if((this.c&4)!==0){var s=this.r
if((s.a&30)===0)s.aB(null)}A.rm(this.b)}}
A.et.prototype={
gba(){return A.cd.prototype.gba.call(this)&&(this.c&2)===0},
b6(){if((this.c&2)!==0)return new A.bk(u.o)
return this.h1()},
aQ(a){var s=this,r=s.d
if(r==null)return
if(r===s.e){s.c|=2
r.dz(a)
s.c&=4294967293
if(s.d==null)s.cj()
return}s.dW(new A.mh(s,a))},
be(){var s=this
if(s.d!=null)s.dW(new A.mi(s))
else s.r.aB(null)}}
A.mh.prototype={
$1(a){a.dz(this.b)},
$S(){return this.a.$ti.i("~(bo<1>)")}}
A.mi.prototype={
$1(a){a.hs()},
$S(){return this.a.$ti.i("~(bo<1>)")}}
A.e0.prototype={
aQ(a){var s
for(s=this.d;s!=null;s=s.ch)s.bw(new A.e8(a))},
be(){var s=this.d
if(s!=null)for(;s!=null;s=s.ch)s.bw(B.U)
else this.r.aB(null)}}
A.jr.prototype={
$0(){this.c.a(null)
this.b.dK(null)},
$S:0}
A.jt.prototype={
$2(a,b){var s=this,r=s.a,q=--r.b
if(r.a!=null){r.a=null
r.d=a
r.c=b
if(q===0||s.c)s.d.aC(new A.ad(a,b))}else if(q===0&&!s.c){q=r.d
q.toString
r=r.c
r.toString
s.d.aC(new A.ad(q,r))}},
$S:17}
A.js.prototype={
$1(a){var s,r,q,p,o,n,m=this,l=m.a,k=--l.b,j=l.a
if(j!=null){J.d9(j,m.b,a)
if(J.k(k,0)){l=m.d
s=A.c([],l.i("o<0>"))
for(q=j,p=q.length,o=0;o<q.length;q.length===p||(0,A.M)(q),++o){r=q[o]
n=r
if(n==null)n=l.a(n)
J.eR(s,n)}m.c.bA(s)}}else if(J.k(k,0)&&!m.f){s=l.d
s.toString
l=l.c
l.toString
m.c.aC(new A.ad(s,l))}},
$S(){return this.d.i("E(0)")}}
A.e5.prototype={
cS(a,b){var s=this.a
if((s.a&30)!==0)throw A.a(A.az("Future already completed"))
s.bx(A.wo(a,b))},
bi(a){return this.cS(a,null)},
$if2:1}
A.aA.prototype={
aF(a){var s=this.a
if((s.a&30)!==0)throw A.a(A.az("Future already completed"))
s.aB(a)},
bR(){return this.aF(null)}}
A.bG.prototype={
kr(a){if((this.c&15)!==6)return!0
return this.b.b.c7(this.d,a.a)},
kd(a){var s,r=this.e,q=null,p=a.a,o=this.b.b
if(t.U.b(r))q=o.fp(r,p,a.b)
else q=o.c7(r,p)
try{p=q
return p}catch(s){if(t.eK.b(A.Q(s))){if((this.c&1)!==0)throw A.a(A.aw("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.a(A.aw("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.C.prototype={
bp(a,b,c){var s,r,q=$.x
if(q===B.h){if(b!=null&&!t.U.b(b)&&!t.bI.b(b))throw A.a(A.cq(b,"onError",u.c))}else if(b!=null)b=A.rh(b,q)
s=new A.C(q,c.i("C<0>"))
r=b==null?1:3
this.bv(new A.bG(s,r,a,b,this.$ti.i("@<1>").G(c).i("bG<1,2>")))
return s},
ai(a,b){return this.bp(a,null,b)},
er(a,b,c){var s=new A.C($.x,c.i("C<0>"))
this.bv(new A.bG(s,19,a,b,this.$ti.i("@<1>").G(c).i("bG<1,2>")))
return s},
bQ(a){var s=this.$ti,r=$.x,q=new A.C(r,s)
if(r!==B.h)a=A.rh(a,r)
this.bv(new A.bG(q,2,null,a,s.i("bG<1,1>")))
return q},
j0(a){this.a=this.a&1|16
this.c=a},
by(a){this.a=a.a&30|this.a&1
this.c=a.c},
bv(a){var s=this,r=s.a
if(r<=3){a.a=s.c
s.c=a}else{if((r&4)!==0){r=s.c
if((r.a&24)===0){r.bv(a)
return}s.by(r)}A.d1(null,null,s.b,new A.lB(s,a))}},
ee(a){var s,r,q,p,o,n=this,m={}
m.a=a
if(a==null)return
s=n.a
if(s<=3){r=n.c
n.c=a
if(r!=null){q=a.a
for(p=a;q!=null;p=q,q=o)o=q.a
p.a=r}}else{if((s&4)!==0){s=n.c
if((s.a&24)===0){s.ee(a)
return}n.by(s)}m.a=n.bJ(a)
A.d1(null,null,n.b,new A.lF(m,n))}},
bc(){var s=this.c
this.c=null
return this.bJ(s)},
bJ(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
dK(a){var s=this,r=s.bc()
s.a=8
s.c=a
A.cg(s,r)},
bA(a){var s=this,r=s.bc()
s.a=8
s.c=a
A.cg(s,r)},
hw(a){var s,r,q=this
if((a.a&16)!==0){s=q.b===a.b
s=!(s||s)}else s=!1
if(s)return
r=q.bc()
q.by(a)
A.cg(q,r)},
aC(a){var s=this.bc()
this.j0(a)
A.cg(this,s)},
hv(a,b){this.aC(new A.ad(a,b))},
aB(a){if(this.$ti.i("I<1>").b(a)){this.dF(a)
return}this.ho(a)},
ho(a){this.a^=2
A.d1(null,null,this.b,new A.lD(this,a))},
dF(a){A.oT(a,this,!1)
return},
bx(a){this.a^=2
A.d1(null,null,this.b,new A.lC(this,a))},
$iI:1}
A.lB.prototype={
$0(){A.cg(this.a,this.b)},
$S:0}
A.lF.prototype={
$0(){A.cg(this.b,this.a.a)},
$S:0}
A.lE.prototype={
$0(){A.oT(this.a.a,this.b,!0)},
$S:0}
A.lD.prototype={
$0(){this.a.bA(this.b)},
$S:0}
A.lC.prototype={
$0(){this.a.aC(this.b)},
$S:0}
A.lI.prototype={
$0(){var s,r,q,p,o,n,m,l,k=this,j=null
try{q=k.a.a
j=q.b.b.fo(q.d)}catch(p){s=A.Q(p)
r=A.aM(p)
if(k.c&&k.b.a.c.a===s){q=k.a
q.c=k.b.a.c}else{q=s
o=r
if(o==null)o=A.i9(q)
n=k.a
n.c=new A.ad(q,o)
q=n}q.b=!0
return}if(j instanceof A.C&&(j.a&24)!==0){if((j.a&16)!==0){q=k.a
q.c=j.c
q.b=!0}return}if(j instanceof A.C){m=k.b.a
l=new A.C(m.b,m.$ti)
j.bp(new A.lJ(l,m),new A.lK(l),t.H)
q=k.a
q.c=l
q.b=!1}},
$S:0}
A.lJ.prototype={
$1(a){this.a.hw(this.b)},
$S:10}
A.lK.prototype={
$2(a,b){this.a.aC(new A.ad(a,b))},
$S:27}
A.lH.prototype={
$0(){var s,r,q,p,o,n
try{q=this.a
p=q.a
q.c=p.b.b.c7(p.d,this.b)}catch(o){s=A.Q(o)
r=A.aM(o)
q=s
p=r
if(p==null)p=A.i9(q)
n=this.a
n.c=new A.ad(q,p)
n.b=!0}},
$S:0}
A.lG.prototype={
$0(){var s,r,q,p,o,n,m,l=this
try{s=l.a.a.c
p=l.b
if(p.a.kr(s)&&p.a.e!=null){p.c=p.a.kd(s)
p.b=!1}}catch(o){r=A.Q(o)
q=A.aM(o)
p=l.a.a.c
if(p.a===r){n=l.b
n.c=p
p=n}else{p=r
n=q
if(n==null)n=A.i9(p)
m=l.b
m.c=new A.ad(p,n)
p=m}p.b=!0}},
$S:0}
A.h7.prototype={}
A.cM.prototype={
gk(a){var s={},r=new A.C($.x,t.fJ)
s.a=0
this.f8(new A.kM(s,this),!0,new A.kN(s,r),r.ghu())
return r}}
A.kM.prototype={
$1(a){++this.a.a},
$S(){return A.n(this.b).i("~(1)")}}
A.kN.prototype={
$0(){this.b.dK(this.a.a)},
$S:0}
A.e6.prototype={
gB(a){return(A.cJ(this.a)^892482866)>>>0},
M(a,b){if(b==null)return!1
if(this===b)return!0
return b instanceof A.P&&b.a===this.a}}
A.e7.prototype={
e9(){return this.w.iP(this)},
cF(){},
cG(){}}
A.bo.prototype={
a2(){if(((this.e&=4294967279)&8)===0)this.dE()
var s=$.pk()
return s},
dE(){var s,r=this,q=r.e|=8
if((q&128)!==0){s=r.r
if(s.a===1)s.a=3}if((q&64)===0)r.r=null
r.f=r.e9()},
dz(a){var s=this.e
if((s&8)!==0)return
if(s<64)this.aQ(a)
else this.bw(new A.e8(a))},
hs(){var s=this,r=s.e
if((r&8)!==0)return
r|=2
s.e=r
if(r<64)s.be()
else s.bw(B.U)},
cF(){},
cG(){},
e9(){return null},
bw(a){var s,r,q=this,p=q.r
if(p==null)p=q.r=new A.hm()
s=p.c
if(s==null)p.b=p.c=a
else{s.sbn(a)
p.c=a}r=q.e
if((r&128)===0){r|=128
q.e=r
if(r<256)p.dk(q)}},
aQ(a){var s=this,r=s.e
s.e=r|64
s.d.dc(s.a,a)
s.e&=4294967231
s.hr((r&4)!==0)},
be(){this.dE()
this.e|=16
new A.ls(this).$0()},
hr(a){var s,r,q=this,p=q.e
if((p&128)!==0&&q.r.c==null){p=q.e=p&4294967167
s=!1
if((p&4)!==0)if(p<256){s=q.r
s=s==null?null:s.c==null
s=s!==!1}if(s){p&=4294967291
q.e=p}}for(;;a=r){if((p&8)!==0){q.r=null
return}r=(p&4)!==0
if(a===r)break
q.e=p^64
if(r)q.cF()
else q.cG()
p=q.e&=4294967231}if((p&128)!==0&&p<256)q.r.dk(q)},
$ibB:1}
A.ls.prototype={
$0(){var s=this.a,r=s.e
if((r&16)===0)return
s.e=r|74
s.d.c6(s.c)
s.e&=4294967231},
$S:0}
A.er.prototype={
f8(a,b,c,d){return this.a.j7(a,d,c,b===!0)},
a5(a){return this.f8(a,null,null,null)}}
A.hb.prototype={
gbn(){return this.a},
sbn(a){return this.a=a}}
A.e8.prototype={
ff(a){a.aQ(this.b)}}
A.lx.prototype={
ff(a){a.be()},
gbn(){return null},
sbn(a){throw A.a(A.az("No events after a done."))}}
A.hm.prototype={
dk(a){var s=this,r=s.a
if(r===1)return
if(r>=1){s.a=1
return}A.rI(new A.lW(s,a))
s.a=1}}
A.lW.prototype={
$0(){var s,r,q=this.a,p=q.a
q.a=0
if(p===3)return
s=q.b
r=s.gbn()
q.b=r
if(r==null)q.c=null
s.ff(this.b)},
$S:0}
A.cT.prototype={
a2(){this.a=-1
this.c=null
return $.pk()},
iy(){var s,r=this,q=r.a-1
if(q===0){r.a=-1
s=r.c
if(s!=null){r.c=null
r.b.c6(s)}}else r.a=q},
$ibB:1}
A.hu.prototype={}
A.mu.prototype={}
A.m8.prototype={
c6(a){var s,r,q
try{if(B.h===$.x){a.$0()
return}A.rj(null,null,this,a)}catch(q){s=A.Q(q)
r=A.aM(q)
A.hJ(s,r)}},
kS(a,b){var s,r,q
try{if(B.h===$.x){a.$1(b)
return}A.rk(null,null,this,a,b)}catch(q){s=A.Q(q)
r=A.aM(q)
A.hJ(s,r)}},
dc(a,b){return this.kS(a,b,t.z)},
eI(a,b,c){return new A.mc(this,a,c,b)},
jw(a,b,c,d){return new A.m9(this,a,c,d,b)},
cR(a){return new A.ma(this,a)},
eJ(a,b){return new A.mb(this,a,b)},
kP(a){if($.x===B.h)return a.$0()
return A.rj(null,null,this,a)},
fo(a){return this.kP(a,t.z)},
kR(a,b){if($.x===B.h)return a.$1(b)
return A.rk(null,null,this,a,b)},
c7(a,b){var s=t.z
return this.kR(a,b,s,s)},
kQ(a,b,c){if($.x===B.h)return a.$2(b,c)
return A.wK(null,null,this,a,b,c)},
fp(a,b,c){var s=t.z
return this.kQ(a,b,c,s,s,s)},
kL(a){return a},
da(a){var s=t.z
return this.kL(a,s,s,s)}}
A.mc.prototype={
$1(a){return this.a.c7(this.b,a)},
$S(){return this.d.i("@<0>").G(this.c).i("1(2)")}}
A.m9.prototype={
$2(a,b){return this.a.fp(this.b,a,b)},
$S(){return this.e.i("@<0>").G(this.c).G(this.d).i("1(2,3)")}}
A.ma.prototype={
$0(){return this.a.c6(this.b)},
$S:0}
A.mb.prototype={
$1(a){return this.a.dc(this.b,a)},
$S(){return this.c.i("~(0)")}}
A.n8.prototype={
$0(){A.u7(this.a,this.b)},
$S:0}
A.ed.prototype={
gk(a){return this.a},
gu(a){return this.a===0},
gF(a){return this.a!==0},
gL(){return new A.ch(this,this.$ti.i("ch<1>"))},
gad(){var s=this.$ti
return A.k5(new A.ch(this,s.i("ch<1>")),new A.lN(this),s.c,s.y[1])},
A(a){var s,r
if(typeof a=="string"&&a!=="__proto__"){s=this.b
return s==null?!1:s[a]!=null}else if(typeof a=="number"&&(a&1073741823)===a){r=this.c
return r==null?!1:r[a]!=null}else return this.hC(a)},
hC(a){var s=this.d
if(s==null)return!1
return this.am(this.dY(s,a),a)>=0},
h(a,b){var s,r,q
if(typeof b=="string"&&b!=="__proto__"){s=this.b
r=s==null?null:A.oU(s,b)
return r}else if(typeof b=="number"&&(b&1073741823)===b){q=this.c
r=q==null?null:A.oU(q,b)
return r}else return this.i_(b)},
i_(a){var s,r,q=this.d
if(q==null)return null
s=this.dY(q,a)
r=this.am(s,a)
return r<0?null:s[r+1]},
l(a,b,c){var s,r,q,p,o,n,m=this
if(typeof b=="string"&&b!=="__proto__"){s=m.b
m.dI(s==null?m.b=A.oV():s,b,c)}else if(typeof b=="number"&&(b&1073741823)===b){r=m.c
m.dI(r==null?m.c=A.oV():r,b,c)}else{q=m.d
if(q==null)q=m.d=A.oV()
p=A.eN(b)&1073741823
o=q[p]
if(o==null){A.oW(q,p,[b,c]);++m.a
m.e=null}else{n=m.am(o,b)
if(n>=0)o[n+1]=c
else{o.push(b,c);++m.a
m.e=null}}}},
C(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.b7(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.b7(s.c,b)
else return s.cJ(b)},
cJ(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=A.eN(a)&1073741823
r=n[s]
q=o.am(r,a)
if(q<0)return null;--o.a
o.e=null
p=r.splice(q,2)[1]
if(0===r.length)delete n[s]
return p},
J(a,b){var s,r,q,p,o,n=this,m=n.dL()
for(s=m.length,r=n.$ti.y[1],q=0;q<s;++q){p=m[q]
o=n.h(0,p)
b.$2(p,o==null?r.a(o):o)
if(m!==n.e)throw A.a(A.T(n))}},
dL(){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.e
if(h!=null)return h
h=A.c6(i.a,null,!1,t.z)
s=i.b
r=0
if(s!=null){q=Object.getOwnPropertyNames(s)
p=q.length
for(o=0;o<p;++o){h[r]=q[o];++r}}n=i.c
if(n!=null){q=Object.getOwnPropertyNames(n)
p=q.length
for(o=0;o<p;++o){h[r]=+q[o];++r}}m=i.d
if(m!=null){q=Object.getOwnPropertyNames(m)
p=q.length
for(o=0;o<p;++o){l=m[q[o]]
k=l.length
for(j=0;j<k;j+=2){h[r]=l[j];++r}}}return i.e=h},
dI(a,b,c){if(a[b]==null){++this.a
this.e=null}A.oW(a,b,c)},
b7(a,b){var s
if(a!=null&&a[b]!=null){s=A.oU(a,b)
delete a[b];--this.a
this.e=null
return s}else return null},
dY(a,b){return a[A.eN(b)&1073741823]}}
A.lN.prototype={
$1(a){var s=this.a,r=s.h(0,a)
return r==null?s.$ti.y[1].a(r):r},
$S(){return this.a.$ti.i("2(1)")}}
A.ee.prototype={
am(a,b){var s,r,q
if(a==null)return-1
s=a.length
for(r=0;r<s;r+=2){q=a[r]
if(q==null?b==null:q===b)return r}return-1}}
A.ch.prototype={
gk(a){return this.a.a},
gu(a){return this.a.a===0},
gF(a){return this.a.a!==0},
gq(a){var s=this.a
return new A.hg(s,s.dL(),this.$ti.i("hg<1>"))},
t(a,b){return this.a.A(b)}}
A.hg.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s=this,r=s.b,q=s.c,p=s.a
if(r!==p.e)throw A.a(A.T(p))
else if(q>=r.length){s.d=null
return!1}else{s.d=r[q]
s.c=q+1
return!0}}}
A.bp.prototype={
gq(a){var s=this,r=new A.cU(s,s.r,A.n(s).i("cU<1>"))
r.c=s.e
return r},
gk(a){return this.a},
gu(a){return this.a===0},
gF(a){return this.a!==0},
t(a,b){var s,r
if(typeof b=="string"&&b!=="__proto__"){s=this.b
if(s==null)return!1
return s[b]!=null}else{r=this.hB(b)
return r}},
hB(a){var s=this.d
if(s==null)return!1
return this.am(s[this.co(a)],a)>=0},
gT(a){var s=this.e
if(s==null)throw A.a(A.az("No elements"))
return s.a},
v(a,b){var s,r,q=this
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.dH(s==null?q.b=A.oX():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.dH(r==null?q.c=A.oX():r,b)}else return q.bz(b)},
bz(a){var s,r,q=this,p=q.d
if(p==null)p=q.d=A.oX()
s=q.co(a)
r=p[s]
if(r==null)p[s]=[q.cn(a)]
else{if(q.am(r,a)>=0)return!1
r.push(q.cn(a))}return!0},
C(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.b7(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.b7(s.c,b)
else return s.cJ(b)},
cJ(a){var s,r,q,p,o=this,n=o.d
if(n==null)return!1
s=o.co(a)
r=n[s]
q=o.am(r,a)
if(q<0)return!1
p=r.splice(q,1)[0]
if(0===r.length)delete n[s]
o.dJ(p)
return!0},
dH(a,b){if(a[b]!=null)return!1
a[b]=this.cn(b)
return!0},
b7(a,b){var s
if(a==null)return!1
s=a[b]
if(s==null)return!1
this.dJ(s)
delete a[b]
return!0},
cm(){this.r=this.r+1&1073741823},
cn(a){var s,r=this,q=new A.lV(a)
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.c=s
r.f=s.b=q}++r.a
r.cm()
return q},
dJ(a){var s=this,r=a.c,q=a.b
if(r==null)s.e=q
else r.b=q
if(q==null)s.f=r
else q.c=r;--s.a
s.cm()},
co(a){return J.av(a)&1073741823},
am(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.k(a[r].a,b))return r
return-1}}
A.lV.prototype={}
A.cU.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.a(A.T(q))
else if(r==null){s.d=null
return!1}else{s.d=r.a
s.c=r.b
return!0}}}
A.k0.prototype={
$2(a,b){this.a.l(0,this.b.a(a),this.c.a(b))},
$S:70}
A.y.prototype={
gq(a){return new A.b1(a,this.gk(a),A.aW(a).i("b1<y.E>"))},
N(a,b){return this.h(a,b)},
gu(a){return this.gk(a)===0},
gF(a){return!this.gu(a)},
gT(a){if(this.gk(a)===0)throw A.a(A.b0())
return this.h(a,0)},
t(a,b){var s,r=this.gk(a)
for(s=0;s<r;++s){if(J.k(this.h(a,s),b))return!0
if(r!==this.gk(a))throw A.a(A.T(a))}return!1},
cZ(a,b){var s,r=this.gk(a)
for(s=0;s<r;++s){if(!b.$1(this.h(a,s)))return!1
if(r!==this.gk(a))throw A.a(A.T(a))}return!0},
dh(a,b){return new A.aU(a,b,A.aW(a).i("aU<y.E>"))},
ab(a,b,c){return new A.aj(a,b,A.aW(a).i("@<y.E>").G(c).i("aj<1,2>"))},
a8(a,b){return A.dU(a,b,null,A.aW(a).i("y.E"))},
fq(a,b){return A.dU(a,0,A.eL(b,"count",t.S),A.aW(a).i("y.E"))},
v(a,b){var s=this.gk(a)
this.sk(a,s+1)
this.l(a,s,b)},
ht(a,b,c){var s,r=this,q=r.gk(a),p=c-b
for(s=c;s<q;++s)r.l(a,s-p,r.h(a,s))
r.sk(a,q-p)},
a6(a,b){this.hU(a,b,!1)},
hU(a,b,c){var s,r,q=this,p=A.c([],A.aW(a).i("o<y.E>")),o=q.gk(a)
for(s=0;s<o;++s){r=q.h(a,s)
if(J.k(b.$1(r),!1))p.push(r)
if(o!==q.gk(a))throw A.a(A.T(a))}if(p.length!==q.gk(a)){q.b3(a,0,p.length,p)
q.sk(a,p.length)}},
b1(a,b,c){A.bg(b,c,this.gk(a))
if(c>b)this.ht(a,b,c)},
k7(a,b,c,d){var s
A.bg(b,c,this.gk(a))
for(s=b;s<c;++s)this.l(a,s,d)},
U(a,b,c,d,e){var s,r,q,p
A.bg(b,c,this.gk(a))
s=c-b
if(s===0)return
A.aF(e,"skipCount")
if(t.j.b(d)){r=e
q=d}else{q=J.hS(d,e).de(0,!1)
r=0}if(r+s>q.length)throw A.a(A.pW())
if(r<b)for(p=s-1;p>=0;--p)this.l(a,b+p,q[r+p])
else for(p=0;p<s;++p)this.l(a,b+p,q[r+p])},
b3(a,b,c,d){return this.U(a,b,c,d,0)},
j(a){return A.fr(a,"[","]")},
$il:1,
$if:1,
$iv:1}
A.F.prototype={
Y(a,b,c){var s=A.n(this)
return A.q3(this,s.i("F.K"),s.i("F.V"),b,c)},
J(a,b){var s,r,q,p
for(s=this.gL(),s=s.gq(s),r=A.n(this).i("F.V");s.m();){q=s.gn()
p=this.h(0,q)
b.$2(q,p==null?r.a(p):p)}},
gaf(){return this.gL().ab(0,new A.k3(this),A.n(this).i("R<F.K,F.V>"))},
jo(a){var s,r,q
for(s=A.n(a),r=new A.cD(J.ah(a.a),a.b,s.i("cD<1,2>")),s=s.y[1];r.m();){q=r.a
if(q==null)q=s.a(q)
this.l(0,q.a,q.b)}},
a6(a,b){var s,r,q,p,o=this,n=A.n(o),m=A.c([],n.i("o<F.K>"))
for(s=o.gL(),s=s.gq(s),n=n.i("F.V");s.m();){r=s.gn()
q=o.h(0,r)
if(b.$2(r,q==null?n.a(q):q))m.push(r)}for(n=m.length,p=0;p<m.length;m.length===n||(0,A.M)(m),++p)o.C(0,m[p])},
A(a){return this.gL().t(0,a)},
gk(a){var s=this.gL()
return s.gk(s)},
gu(a){var s=this.gL()
return s.gu(s)},
gF(a){var s=this.gL()
return s.gF(s)},
gad(){return new A.eg(this,A.n(this).i("eg<F.K,F.V>"))},
j(a){return A.oI(this)},
$iz:1}
A.k3.prototype={
$1(a){var s=this.a,r=s.h(0,a)
if(r==null)r=A.n(s).i("F.V").a(r)
return new A.R(a,r,A.n(s).i("R<F.K,F.V>"))},
$S(){return A.n(this.a).i("R<F.K,F.V>(F.K)")}}
A.k4.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.d(a)
r.a=(r.a+=s)+": "
s=A.d(b)
r.a+=s},
$S:35}
A.eg.prototype={
gk(a){var s=this.a
return s.gk(s)},
gu(a){var s=this.a
return s.gu(s)},
gF(a){var s=this.a
return s.gF(s)},
gT(a){var s=this.a,r=s.gL()
r=s.h(0,r.gT(r))
return r==null?this.$ti.y[1].a(r):r},
gq(a){var s=this.a,r=s.gL()
return new A.hl(r.gq(r),s,this.$ti.i("hl<1,2>"))}}
A.hl.prototype={
m(){var s=this,r=s.a
if(r.m()){s.c=s.b.h(0,r.gn())
return!0}s.c=null
return!1},
gn(){var s=this.c
return s==null?this.$ti.y[1].a(s):s}}
A.hy.prototype={
l(a,b,c){throw A.a(A.V("Cannot modify unmodifiable map"))}}
A.dE.prototype={
Y(a,b,c){return this.a.Y(0,b,c)},
h(a,b){return this.a.h(0,b)},
l(a,b,c){this.a.l(0,b,c)},
A(a){return this.a.A(a)},
J(a,b){this.a.J(0,b)},
gu(a){var s=this.a
return s.gu(s)},
gF(a){var s=this.a
return s.gF(s)},
gk(a){var s=this.a
return s.gk(s)},
gL(){return this.a.gL()},
j(a){return this.a.j(0)},
gad(){return this.a.gad()},
gaf(){return this.a.gaf()},
$iz:1}
A.bD.prototype={
Y(a,b,c){return new A.bD(this.a.Y(0,b,c),b.i("@<0>").G(c).i("bD<1,2>"))}}
A.dA.prototype={
gq(a){var s=this
return new A.hk(s,s.c,s.d,s.b,s.$ti.i("hk<1>"))},
gu(a){return this.b===this.c},
gk(a){return(this.c-this.b&this.a.length-1)>>>0},
gT(a){var s=this,r=s.b
if(r===s.c)throw A.a(A.b0())
r=s.a[r]
return r==null?s.$ti.c.a(r):r},
N(a,b){var s=this,r=s.gk(0)
if(0>b||b>=r)A.ao(A.fq(b,r,s,null,"index"))
r=s.a
r=r[(s.b+b&r.length-1)>>>0]
return r==null?s.$ti.c.a(r):r},
j(a){return A.fr(this,"{","}")},
fl(){var s,r,q=this,p=q.b
if(p===q.c)throw A.a(A.b0());++q.d
s=q.a
r=s[p]
if(r==null)r=q.$ti.c.a(r)
s[p]=null
q.b=(p+1&s.length-1)>>>0
return r},
bz(a){var s,r,q=this,p=q.a,o=q.c
p[o]=a
p=p.length
o=(o+1&p-1)>>>0
q.c=o
if(q.b===o){s=A.c6(p*2,null,!1,q.$ti.i("1?"))
p=q.a
o=q.b
r=p.length-o
B.c.U(s,0,r,p,o)
B.c.U(s,r,r+q.b,q.a,0)
q.b=0
q.c=q.a.length
q.a=s}++q.d}}
A.hk.prototype={
gn(){var s=this.e
return s==null?this.$ti.c.a(s):s},
m(){var s,r=this,q=r.a
if(r.c!==q.d)A.ao(A.T(q))
s=r.d
if(s===r.b){r.e=null
return!1}q=q.a
r.e=q[s]
r.d=(s+1&q.length-1)>>>0
return!0}}
A.bh.prototype={
gu(a){return this.gk(this)===0},
gF(a){return this.gk(this)!==0},
aR(a,b){var s
for(s=b.a,s=new A.cA(s,s.r,s.e);s.m();)this.v(0,s.d)},
ab(a,b,c){return new A.bY(this,b,A.n(this).i("@<1>").G(c).i("bY<1,2>"))},
j(a){return A.fr(this,"{","}")},
cZ(a,b){var s
for(s=this.gq(this);s.m();)if(!b.$1(s.gn()))return!1
return!0},
ag(a,b){var s,r,q=this.gq(this)
if(!q.m())return""
s=J.A(q.gn())
if(!q.m())return s
if(b.length===0){r=s
do r+=A.d(q.gn())
while(q.m())}else{r=s
do r=r+b+A.d(q.gn())
while(q.m())}return r.charCodeAt(0)==0?r:r},
a8(a,b){return A.qe(this,b,A.n(this).c)},
gT(a){var s=this.gq(this)
if(!s.m())throw A.a(A.b0())
return s.gn()},
N(a,b){var s,r
A.aF(b,"index")
s=this.gq(this)
for(r=b;s.m();){if(r===0)return s.gn();--r}throw A.a(A.fq(b,b-r,this,null,"index"))},
$il:1,
$if:1,
$ibA:1}
A.eo.prototype={}
A.eB.prototype={}
A.hi.prototype={
h(a,b){var s,r=this.b
if(r==null)return this.c.h(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.iK(b):s}},
gk(a){return this.b==null?this.c.a:this.aL().length},
gu(a){return this.gk(0)===0},
gF(a){return this.gk(0)>0},
gL(){if(this.b==null){var s=this.c
return new A.U(s,A.n(s).i("U<1>"))}return new A.hj(this)},
gad(){var s,r=this
if(r.b==null){s=r.c
return new A.ba(s,A.n(s).i("ba<2>"))}return A.k5(r.aL(),new A.lR(r),t.N,t.z)},
l(a,b,c){var s,r,q=this
if(q.b==null)q.c.l(0,b,c)
else if(q.A(b)){s=q.b
s[b]=c
r=q.a
if(r==null?s!=null:r!==s)r[b]=null}else q.ev().l(0,b,c)},
A(a){if(this.b==null)return this.c.A(a)
if(typeof a!="string")return!1
return Object.prototype.hasOwnProperty.call(this.a,a)},
C(a,b){if(this.b!=null&&!this.A(b))return null
return this.ev().C(0,b)},
J(a,b){var s,r,q,p,o=this
if(o.b==null)return o.c.J(0,b)
s=o.aL()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.mG(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.a(A.T(o))}},
aL(){var s=this.c
if(s==null)s=this.c=A.c(Object.keys(this.a),t.s)
return s},
ev(){var s,r,q,p,o,n=this
if(n.b==null)return n.c
s=A.i(t.N,t.z)
r=n.aL()
for(q=0;p=r.length,q<p;++q){o=r[q]
s.l(0,o,n.h(0,o))}if(p===0)r.push("")
else B.c.I(r)
n.a=n.b=null
return n.c=s},
iK(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.mG(this.a[a])
return this.b[a]=s}}
A.lR.prototype={
$1(a){return this.a.h(0,a)},
$S:34}
A.hj.prototype={
gk(a){return this.a.gk(0)},
N(a,b){var s=this.a
return s.b==null?s.gL().N(0,b):s.aL()[b]},
gq(a){var s=this.a
if(s.b==null){s=s.gL()
s=s.gq(s)}else{s=s.aL()
s=new J.cr(s,s.length,A.aV(s).i("cr<1>"))}return s},
t(a,b){return this.a.A(b)}}
A.ef.prototype={
D(){var s,r,q=this
q.h2()
s=q.a
r=s.a
s.a=""
s=q.c
s.v(0,A.rf(r.charCodeAt(0)==0?r:r,q.b))
s.D()}}
A.mp.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:true})
return s}catch(r){}return null},
$S:36}
A.mo.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:false})
return s}catch(r){}return null},
$S:36}
A.ic.prototype={
kt(a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a="Invalid base64 encoding length "
a2=A.bg(a1,a2,a0.length)
s=$.t4()
for(r=a1,q=r,p=null,o=-1,n=-1,m=0;r<a2;r=l){l=r+1
k=a0.charCodeAt(r)
if(k===37){j=l+2
if(j<=a2){i=A.nq(a0.charCodeAt(l))
h=A.nq(a0.charCodeAt(l+1))
g=i*16+h-(h&256)
if(g===37)g=-1
l=j}else g=-1}else g=k
if(0<=g&&g<=127){f=s[g]
if(f>=0){g=u.n.charCodeAt(f)
if(g===k)continue
k=g}else{if(f===-1){if(o<0){e=p==null?null:p.a.length
if(e==null)e=0
o=e+(r-q)
n=r}++m
if(k===61)continue}k=g}if(f!==-2){if(p==null){p=new A.a_("")
e=p}else e=p
e.a+=B.a.p(a0,q,r)
d=A.al(k)
e.a+=d
q=l
continue}}throw A.a(A.W("Invalid base64 data",a0,r))}if(p!=null){e=B.a.p(a0,q,a2)
e=p.a+=e
d=e.length
if(o>=0)A.pG(a0,n,a2,o,m,d)
else{c=B.b.a7(d-1,4)+1
if(c===1)throw A.a(A.W(a,a0,a2))
while(c<4){e+="="
p.a=e;++c}}e=p.a
return B.a.b2(a0,a1,a2,e.charCodeAt(0)==0?e:e)}b=a2-a1
if(o>=0)A.pG(a0,n,a2,o,m,b)
else{c=B.b.a7(b,4)
if(c===1)throw A.a(A.W(a,a0,a2))
if(c>1)a0=B.a.b2(a0,a2,a2,c===2?"==":"=")}return a0}}
A.id.prototype={
ak(a){return new A.mn(new A.hB(new A.eE(!1),a,a.a),new A.ll(u.n))}}
A.ll.prototype={
jI(a){return new Uint8Array(a)},
jX(a,b,c,d){var s,r=this,q=(r.a&3)+(c-b),p=B.b.V(q,3),o=p*4
if(d&&q-p*3>0)o+=4
s=r.jI(o)
r.a=A.v7(r.b,a,b,c,d,s,0,r.a)
if(o>0)return s
return null}}
A.lm.prototype={
v(a,b){this.dN(b,0,b.length,!1)},
D(){this.dN(B.bm,0,0,!0)}}
A.mn.prototype={
dN(a,b,c,d){var s=this.b.jX(a,b,c,d)
if(s!=null)this.a.aS(s,0,s.length,d)}}
A.is.prototype={}
A.lt.prototype={
v(a,b){this.a.a.a+=b},
D(){this.a.D()}}
A.eZ.prototype={}
A.hr.prototype={
v(a,b){this.b.push(b)},
D(){this.a.$1(this.b)}}
A.f1.prototype={}
A.df.prototype={
kc(a){return new A.hf(this,a)},
ak(a){throw A.a(A.V("This converter does not support chunked conversions: "+this.j(0)))}}
A.hf.prototype={
ak(a){return this.a.ak(new A.ef(this.b.a,a,new A.a_("")))}}
A.j7.prototype={}
A.dw.prototype={
j(a){var s=A.fh(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+s}}
A.fw.prototype={
j(a){return"Cyclic error in JSON stringify"}}
A.jG.prototype={
X(a,b){var s=A.rf(a,this.gjN().a)
return s},
aG(a){return this.X(a,null)},
ar(a,b){var s=A.vd(a,this.gjZ().b,null)
return s},
jW(a){return this.ar(a,null)},
gjZ(){return B.aK},
gjN(){return B.a_}}
A.jI.prototype={
ak(a){return new A.lQ(null,this.b,a)}}
A.lQ.prototype={
v(a,b){var s,r=this
if(r.d)throw A.a(A.az("Only one call to add allowed"))
r.d=!0
s=r.c.eF()
A.qx(b,s,r.b,r.a)
s.D()},
D(){}}
A.jH.prototype={
ak(a){return new A.ef(this.a,a,new A.a_(""))}}
A.lT.prototype={
fA(a){var s,r,q,p,o,n=this,m=a.length
for(s=0,r=0;r<m;++r){q=a.charCodeAt(r)
if(q>92){if(q>=55296){p=q&64512
if(p===55296){o=r+1
o=!(o<m&&(a.charCodeAt(o)&64512)===56320)}else o=!1
if(!o)if(p===56320){p=r-1
p=!(p>=0&&(a.charCodeAt(p)&64512)===55296)}else p=!1
else p=!0
if(p){if(r>s)n.cc(a,s,r)
s=r+1
n.H(92)
n.H(117)
n.H(100)
p=q>>>8&15
n.H(p<10?48+p:87+p)
p=q>>>4&15
n.H(p<10?48+p:87+p)
p=q&15
n.H(p<10?48+p:87+p)}}continue}if(q<32){if(r>s)n.cc(a,s,r)
s=r+1
n.H(92)
switch(q){case 8:n.H(98)
break
case 9:n.H(116)
break
case 10:n.H(110)
break
case 12:n.H(102)
break
case 13:n.H(114)
break
default:n.H(117)
n.H(48)
n.H(48)
p=q>>>4&15
n.H(p<10?48+p:87+p)
p=q&15
n.H(p<10?48+p:87+p)
break}}else if(q===34||q===92){if(r>s)n.cc(a,s,r)
s=r+1
n.H(92)
n.H(q)}}if(s===0)n.a1(a)
else if(s<m)n.cc(a,s,m)},
cl(a){var s,r,q,p
for(s=this.a,r=s.length,q=0;q<r;++q){p=s[q]
if(a==null?p==null:a===p)throw A.a(new A.fw(a,null))}s.push(a)},
cb(a){var s,r,q,p,o=this
if(o.fz(a))return
o.cl(a)
try{s=o.b.$1(a)
if(!o.fz(s)){q=A.q_(a,null,o.gea())
throw A.a(q)}o.a.pop()}catch(p){r=A.Q(p)
q=A.q_(a,r,o.gea())
throw A.a(q)}},
fz(a){var s,r=this
if(typeof a=="number"){if(!isFinite(a))return!1
r.kX(a)
return!0}else if(a===!0){r.a1("true")
return!0}else if(a===!1){r.a1("false")
return!0}else if(a==null){r.a1("null")
return!0}else if(typeof a=="string"){r.a1('"')
r.fA(a)
r.a1('"')
return!0}else if(t.j.b(a)){r.cl(a)
r.kV(a)
r.a.pop()
return!0}else if(t.f.b(a)){r.cl(a)
s=r.kW(a)
r.a.pop()
return s}else return!1},
kV(a){var s,r,q=this
q.a1("[")
s=J.at(a)
if(s.gF(a)){q.cb(s.h(a,0))
for(r=1;r<s.gk(a);++r){q.a1(",")
q.cb(s.h(a,r))}}q.a1("]")},
kW(a){var s,r,q,p,o=this,n={}
if(a.gu(a)){o.a1("{}")
return!0}s=a.gk(a)*2
r=A.c6(s,null,!1,t.X)
q=n.a=0
n.b=!0
a.J(0,new A.lU(n,r))
if(!n.b)return!1
o.a1("{")
for(p='"';q<s;q+=2,p=',"'){o.a1(p)
o.fA(A.aI(r[q]))
o.a1('":')
o.cb(r[q+1])}o.a1("}")
return!0}}
A.lU.prototype={
$2(a,b){var s,r,q,p
if(typeof a!="string")this.a.b=!1
s=this.b
r=this.a
q=r.a
p=r.a=q+1
s[q]=a
r.a=p+1
s[p]=b},
$S:35}
A.lS.prototype={
gea(){var s=this.c
return s instanceof A.a_?s.j(0):null},
kX(a){this.c.br(B.d.j(a))},
a1(a){this.c.br(a)},
cc(a,b,c){this.c.br(B.a.p(a,b,c))},
H(a){this.c.H(a)}}
A.fV.prototype={
v(a,b){this.aS(b,0,b.length,!1)},
eF(){return new A.me(new A.a_(""),this)}}
A.lw.prototype={
D(){this.a.$0()},
H(a){var s=this.b,r=A.al(a)
s.a+=r},
br(a){this.b.a+=a}}
A.me.prototype={
D(){if(this.a.a.length!==0)this.cp()
this.b.D()},
H(a){var s=this.a,r=A.al(a)
if((s.a+=r).length>16)this.cp()},
br(a){if(this.a.a.length!==0)this.cp()
this.b.v(0,a)},
cp(){var s=this.a,r=s.a
s.a=""
this.b.v(0,r.charCodeAt(0)==0?r:r)}}
A.es.prototype={
D(){},
aS(a,b,c,d){var s,r,q
if(b!==0||c!==a.length)for(s=this.a,r=b;r<c;++r){q=A.al(a.charCodeAt(r))
s.a+=q}else this.a.a+=a
if(d)this.D()},
v(a,b){this.a.a+=b},
jv(a){return new A.hB(new A.eE(a),this,this.a)},
eF(){return new A.lw(this.gjy(),this.a)}}
A.hB.prototype={
D(){this.a.k9(this.c)
this.b.D()},
v(a,b){this.aS(b,0,b.length,!1)},
aS(a,b,c,d){var s=this.c,r=this.a.dO(a,b,c,!1)
s.a+=r
if(d)this.D()}}
A.l7.prototype={
aG(a){return B.M.aV(a)}}
A.l9.prototype={
aV(a){var s,r,q=A.bg(0,null,a.length)
if(q===0)return new Uint8Array(0)
s=new Uint8Array(q*3)
r=new A.hA(s)
if(r.dT(a,0,q)!==q)r.bM()
return B.k.b5(s,0,r.b)},
ak(a){return new A.mq(new A.lt(a),new Uint8Array(1024))}}
A.hA.prototype={
bM(){var s=this,r=s.c,q=s.b,p=s.b=q+1
r.$flags&2&&A.a1(r)
r[q]=239
q=s.b=p+1
r[p]=191
s.b=q+1
r[q]=189},
ez(a,b){var s,r,q,p,o=this
if((b&64512)===56320){s=65536+((a&1023)<<10)|b&1023
r=o.c
q=o.b
p=o.b=q+1
r.$flags&2&&A.a1(r)
r[q]=s>>>18|240
q=o.b=p+1
r[p]=s>>>12&63|128
p=o.b=q+1
r[q]=s>>>6&63|128
o.b=p+1
r[p]=s&63|128
return!0}else{o.bM()
return!1}},
dT(a,b,c){var s,r,q,p,o,n,m,l,k=this
if(b!==c&&(a.charCodeAt(c-1)&64512)===55296)--c
for(s=k.c,r=s.$flags|0,q=s.length,p=b;p<c;++p){o=a.charCodeAt(p)
if(o<=127){n=k.b
if(n>=q)break
k.b=n+1
r&2&&A.a1(s)
s[n]=o}else{n=o&64512
if(n===55296){if(k.b+4>q)break
m=p+1
if(k.ez(o,a.charCodeAt(m)))p=m}else if(n===56320){if(k.b+3>q)break
k.bM()}else if(o<=2047){n=k.b
l=n+1
if(l>=q)break
k.b=l
r&2&&A.a1(s)
s[n]=o>>>6|192
k.b=l+1
s[l]=o&63|128}else{n=k.b
if(n+2>=q)break
l=k.b=n+1
r&2&&A.a1(s)
s[n]=o>>>12|224
n=k.b=l+1
s[l]=o>>>6&63|128
k.b=n+1
s[n]=o&63|128}}}return p}}
A.mq.prototype={
D(){if(this.a!==0){this.aS("",0,0,!0)
return}this.d.a.D()},
aS(a,b,c,d){var s,r,q,p,o,n=this
n.b=0
s=b===c
if(s&&!d)return
r=n.a
if(r!==0){if(n.ez(r,!s?a.charCodeAt(b):0))++b
n.a=0}s=n.d
r=n.c
q=c-1
p=r.length-3
do{b=n.dT(a,b,c)
o=d&&b===c
if(b===q&&(a.charCodeAt(b)&64512)===55296){if(d&&n.b<p)n.bM()
else n.a=a.charCodeAt(b);++b}s.v(0,B.k.b5(r,0,n.b))
if(o)s.D()
n.b=0}while(b<c)
if(d)n.D()}}
A.l8.prototype={
aV(a){return new A.eE(this.a).dO(a,0,null,!0)},
ak(a){return a.jv(this.a)}}
A.eE.prototype={
dO(a,b,c,d){var s,r,q,p,o,n,m=this,l=A.bg(b,c,J.a9(a))
if(b===l)return""
if(a instanceof Uint8Array){s=a
r=s
q=0}else{r=A.vN(a,b,l)
l-=b
q=b
b=0}if(d&&l-b>=15){p=m.a
o=A.vM(p,r,b,l)
if(o!=null){if(!p)return o
if(o.indexOf("\ufffd")<0)return o}}o=m.cs(r,b,l,d)
p=m.b
if((p&1)!==0){n=A.qT(p)
m.b=0
throw A.a(A.W(n,a,q+m.c))}return o},
cs(a,b,c,d){var s,r,q=this
if(c-b>1000){s=B.b.V(b+c,2)
r=q.cs(a,b,s,!1)
if((q.b&1)!==0)return r
return r+q.cs(a,s,c,d)}return q.jM(a,b,c,d)},
k9(a){var s,r=this.b
this.b=0
if(r<=32)return
if(this.a){s=A.al(65533)
a.a+=s}else throw A.a(A.W(A.qT(77),null,null))},
jM(a,b,c,d){var s,r,q,p,o,n,m,l=this,k=65533,j=l.b,i=l.c,h=new A.a_(""),g=b+1,f=a[b]
A:for(s=l.a;;){for(;;g=p){r="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFGGGGGGGGGGGGGGGGHHHHHHHHHHHHHHHHHHHHHHHHHHHIHHHJEEBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKCCCCCCCCCCCCDCLONNNMEEEEEEEEEEE".charCodeAt(f)&31
i=j<=32?f&61694>>>r:(f&63|i<<6)>>>0
j=" \x000:XECCCCCN:lDb \x000:XECCCCCNvlDb \x000:XECCCCCN:lDb AAAAA\x00\x00\x00\x00\x00AAAAA00000AAAAA:::::AAAAAGG000AAAAA00KKKAAAAAG::::AAAAA:IIIIAAAAA000\x800AAAAA\x00\x00\x00\x00 AAAAA".charCodeAt(j+r)
if(j===0){q=A.al(i)
h.a+=q
if(g===c)break A
break}else if((j&1)!==0){if(s)switch(j){case 69:case 67:q=A.al(k)
h.a+=q
break
case 65:q=A.al(k)
h.a+=q;--g
break
default:q=A.al(k)
h.a=(h.a+=q)+q
break}else{l.b=j
l.c=g-1
return""}j=0}if(g===c)break A
p=g+1
f=a[g]}p=g+1
f=a[g]
if(f<128){for(;;){if(!(p<c)){o=c
break}n=p+1
f=a[p]
if(f>=128){o=n-1
p=n
break}p=n}if(o-g<20)for(m=g;m<o;++m){q=A.al(a[m])
h.a+=q}else{q=A.qg(a,g,o)
h.a+=q}if(o===c)break A
g=p}else g=p}if(d&&j>32)if(s){s=A.al(k)
h.a+=s}else{l.b=77
l.c=c
return""}l.b=j
l.c=i
s=h.a
return s.charCodeAt(0)==0?s:s}}
A.hD.prototype={}
A.O.prototype={
aH(a){return A.fb(this.b-a.b,this.a-a.a)},
M(a,b){if(b==null)return!1
return b instanceof A.O&&this.a===b.a&&this.b===b.b&&this.c===b.c},
gB(a){return A.bx(this.a,this.b,B.i,B.i)},
f6(a){var s=this.a,r=a.a
if(s>=r)s=s===r&&this.b<a.b
else s=!0
return s},
f5(a){var s=this.a,r=a.a
if(s<=r)s=s===r&&this.b>a.b
else s=!0
return s},
ft(){var s=this
if(s.c)return new A.O(s.a,s.b,!1)
return s},
df(){var s=this
if(s.c)return s
return new A.O(s.a,s.b,!0)},
j(a){var s=this,r=A.pO(A.dO(s)),q=A.b9(A.kr(s)),p=A.b9(A.kq(s)),o=A.b9(A.oL(s)),n=A.b9(A.oM(s)),m=A.b9(A.q8(s)),l=A.iO(A.q7(s)),k=s.b,j=k===0?"":A.iO(k)
k=r+"-"+q
if(s.c)return k+"-"+p+" "+o+":"+n+":"+m+"."+l+j+"Z"
else return k+"-"+p+" "+o+":"+n+":"+m+"."+l+j},
fs(){var s=this,r=A.dO(s)>=-9999&&A.dO(s)<=9999?A.pO(A.dO(s)):A.tX(A.dO(s)),q=A.b9(A.kr(s)),p=A.b9(A.kq(s)),o=A.b9(A.oL(s)),n=A.b9(A.oM(s)),m=A.b9(A.q8(s)),l=A.iO(A.q7(s)),k=s.b,j=k===0?"":A.iO(k)
k=r+"-"+q
if(s.c)return k+"-"+p+"T"+o+":"+n+":"+m+"."+l+j+"Z"
else return k+"-"+p+"T"+o+":"+n+":"+m+"."+l+j}}
A.iP.prototype={
$1(a){if(a==null)return 0
return A.co(a)},
$S:37}
A.iQ.prototype={
$1(a){var s,r,q
if(a==null)return 0
for(s=a.length,r=0,q=0;q<6;++q){r*=10
if(q<s)r+=a.charCodeAt(q)^48}return r},
$S:37}
A.aD.prototype={
aJ(a,b){return B.b.aJ(this.a,b.gl_())},
M(a,b){if(b==null)return!1
return b instanceof A.aD&&this.a===b.a},
gB(a){return B.b.gB(this.a)},
j(a){var s,r,q,p,o,n=this.a,m=B.b.V(n,36e8),l=n%36e8
if(n<0){m=0-m
n=0-l
s="-"}else{n=l
s=""}r=B.b.V(n,6e7)
n%=6e7
q=r<10?"0":""
p=B.b.V(n,1e6)
o=p<10?"0":""
return s+m+":"+q+r+":"+o+p+"."+B.a.b0(B.b.j(n%1e6),6,"0")}}
A.lz.prototype={
j(a){return this.S()}}
A.H.prototype={
gb4(){return A.uE(this)}}
A.eT.prototype={
j(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.fh(s)
return"Assertion failed"}}
A.bm.prototype={}
A.aP.prototype={
gcv(){return"Invalid argument"+(!this.a?"(s)":"")},
gcu(){return""},
j(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.d(p),n=s.gcv()+q+o
if(!s.a)return n
return n+s.gcu()+": "+A.fh(s.gd3())},
gd3(){return this.b}}
A.cK.prototype={
gd3(){return this.b},
gcv(){return"RangeError"},
gcu(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.d(q):""
else if(q==null)s=": Not greater than or equal to "+A.d(r)
else if(q>r)s=": Not in inclusive range "+A.d(r)+".."+A.d(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.d(r)
return s}}
A.fp.prototype={
gd3(){return this.b},
gcv(){return"RangeError"},
gcu(){if(this.b<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gk(a){return this.f}}
A.dX.prototype={
j(a){return"Unsupported operation: "+this.a}}
A.fW.prototype={
j(a){return"UnimplementedError: "+this.a}}
A.bk.prototype={
j(a){return"Bad state: "+this.a}}
A.f5.prototype={
j(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.fh(s)+"."}}
A.fK.prototype={
j(a){return"Out of Memory"},
gb4(){return null},
$iH:1}
A.dR.prototype={
j(a){return"Stack Overflow"},
gb4(){return null},
$iH:1}
A.ec.prototype={
j(a){return"Exception: "+this.a}}
A.b_.prototype={
j(a){var s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=""!==h?"FormatException: "+h:"FormatException",f=this.c,e=this.b
if(typeof e=="string"){if(f!=null)s=f<0||f>e.length
else s=!1
if(s)f=null
if(f==null){if(e.length>78)e=B.a.p(e,0,75)+"..."
return g+"\n"+e}for(r=1,q=0,p=!1,o=0;o<f;++o){n=e.charCodeAt(o)
if(n===10){if(q!==o||!p)++r
q=o+1
p=!1}else if(n===13){++r
q=o+1
p=!0}}g=r>1?g+(" (at line "+r+", character "+(f-q+1)+")\n"):g+(" (at character "+(f+1)+")\n")
m=e.length
for(o=f;o<m;++o){n=e.charCodeAt(o)
if(n===10||n===13){m=o
break}}l=""
if(m-q>78){k="..."
if(f-q<75){j=q+75
i=q}else{if(m-f<75){i=m-75
j=m
k=""}else{i=f-36
j=f+36}l="..."}}else{j=m
i=q
k=""}return g+l+B.a.p(e,i,j)+k+"\n"+B.a.cf(" ",f-i+l.length)+"^\n"}else return f!=null?g+(" (at offset "+A.d(f)+")"):g}}
A.f.prototype={
ab(a,b,c){return A.k5(this,b,A.n(this).i("f.E"),c)},
dh(a,b){return new A.aU(this,b,A.n(this).i("aU<f.E>"))},
t(a,b){var s
for(s=this.gq(this);s.m();)if(J.k(s.gn(),b))return!0
return!1},
cQ(a,b){var s
for(s=this.gq(this);s.m();)if(b.$1(s.gn()))return!0
return!1},
de(a,b){var s=A.n(this).i("f.E")
if(b)s=A.aQ(this,s)
else{s=A.aQ(this,s)
s.$flags=1
s=s}return s},
gk(a){var s,r=this.gq(this)
for(s=0;r.m();)++s
return s},
gu(a){return!this.gq(this).m()},
gF(a){return!this.gu(this)},
a8(a,b){return A.qe(this,b,A.n(this).i("f.E"))},
gT(a){var s=this.gq(this)
if(!s.m())throw A.a(A.b0())
return s.gn()},
N(a,b){var s,r
A.aF(b,"index")
s=this.gq(this)
for(r=b;s.m();){if(r===0)return s.gn();--r}throw A.a(A.fq(b,b-r,this,null,"index"))},
j(a){return A.uf(this,"(",")")}}
A.R.prototype={
j(a){return"MapEntry("+A.d(this.a)+": "+A.d(this.b)+")"}}
A.E.prototype={
gB(a){return A.m.prototype.gB.call(this,0)},
j(a){return"null"}}
A.m.prototype={$im:1,
M(a,b){return this===b},
gB(a){return A.cJ(this)},
j(a){return"Instance of '"+A.fN(this)+"'"},
gK(a){return A.np(this)},
toString(){return this.j(this)}}
A.hw.prototype={
j(a){return""},
$iaS:1}
A.a_.prototype={
gk(a){return this.a.length},
br(a){var s=A.d(a)
this.a+=s},
H(a){var s=A.al(a)
this.a+=s},
j(a){var s=this.a
return s.charCodeAt(0)==0?s:s}}
A.l6.prototype={
$2(a,b){var s,r,q,p=B.a.bY(b,"=")
if(p===-1){if(b!=="")a.l(0,A.mm(b,0,b.length,this.a,!0),"")}else if(p!==0){s=B.a.p(b,0,p)
r=B.a.R(b,p+1)
q=this.a
a.l(0,A.mm(s,0,s.length,q,!0),A.mm(r,0,r.length,q,!0))}return a},
$S:74}
A.l5.prototype={
$2(a,b){throw A.a(A.W("Illegal IPv6 address, "+a,this.a,b))},
$S:75}
A.eC.prototype={
geq(){var s,r,q,p,o=this,n=o.w
if(n===$){s=o.a
r=s.length!==0?s+":":""
q=o.c
p=q==null
if(!p||s==="file"){s=r+"//"
r=o.b
if(r.length!==0)s=s+r+"@"
if(!p)s+=q
r=o.d
if(r!=null)s=s+":"+A.d(r)}else s=r
s+=o.e
r=o.f
if(r!=null)s=s+"?"+r
r=o.r
if(r!=null)s=s+"#"+r
n=o.w=s.charCodeAt(0)==0?s:s}return n},
gfd(){var s,r,q=this,p=q.x
if(p===$){s=q.e
if(s.length!==0&&s.charCodeAt(0)===47)s=B.a.R(s,1)
r=s.length===0?B.a0:A.oH(new A.aj(A.c(s.split("/"),t.s),A.xc(),t.cs),t.N)
q.x!==$&&A.Y()
p=q.x=r}return p},
gB(a){var s,r=this,q=r.y
if(q===$){s=B.a.gB(r.geq())
r.y!==$&&A.Y()
r.y=s
q=s}return q},
gfi(){var s,r=this,q=r.z
if(q===$){s=r.f
s=A.qv(s==null?"":s)
r.z!==$&&A.Y()
q=r.z=new A.bD(s,t.dw)}return q},
gfw(){return this.b},
gbX(){var s=this.c
if(s==null)return""
if(B.a.E(s,"[")&&!B.a.P(s,"v",1))return B.a.p(s,1,s.length-1)
return s},
gd6(){var s=this.d
return s==null?A.qL(this.a):s},
gd7(){var s=this.f
return s==null?"":s},
geZ(){var s=this.r
return s==null?"":s},
gf4(){return this.a.length!==0},
gf1(){return this.c!=null},
gf3(){return this.f!=null},
gf2(){return this.r!=null},
j(a){return this.geq()},
M(a,b){var s,r,q,p=this
if(b==null)return!1
if(p===b)return!0
s=!1
if(t.dD.b(b))if(p.a===b.gdl())if(p.c!=null===b.gf1())if(p.b===b.gfw())if(p.gbX()===b.gbX())if(p.gd6()===b.gd6())if(p.e===b.gfc()){r=p.f
q=r==null
if(!q===b.gf3()){if(q)r=""
if(r===b.gd7()){r=p.r
q=r==null
if(!q===b.gf2()){s=q?"":r
s=s===b.geZ()}}}}return s},
$ifZ:1,
gdl(){return this.a},
gfc(){return this.e}}
A.l4.prototype={
gfv(){var s,r,q,p,o=this,n=null,m=o.c
if(m==null){m=o.a
s=o.b[0]+1
r=B.a.aW(m,"?",s)
q=m.length
if(r>=0){p=A.eD(m,r+1,q,256,!1,!1)
q=r}else p=n
m=o.c=new A.h9("data","",n,n,A.eD(m,s,q,128,!1,!1),p,n)}return m},
j(a){var s=this.a
return this.b[0]===-1?"data:"+s:s}}
A.hs.prototype={
gf4(){return this.b>0},
gf1(){return this.c>0},
gf3(){return this.f<this.r},
gf2(){return this.r<this.a.length},
gdl(){var s=this.w
return s==null?this.w=this.hA():s},
hA(){var s,r=this,q=r.b
if(q<=0)return""
s=q===4
if(s&&B.a.E(r.a,"http"))return"http"
if(q===5&&B.a.E(r.a,"https"))return"https"
if(s&&B.a.E(r.a,"file"))return"file"
if(q===7&&B.a.E(r.a,"package"))return"package"
return B.a.p(r.a,0,q)},
gfw(){var s=this.c,r=this.b+3
return s>r?B.a.p(this.a,r,s-1):""},
gbX(){var s=this.c
return s>0?B.a.p(this.a,s,this.d):""},
gd6(){var s,r=this
if(r.c>0&&r.d+1<r.e)return A.co(B.a.p(r.a,r.d+1,r.e))
s=r.b
if(s===4&&B.a.E(r.a,"http"))return 80
if(s===5&&B.a.E(r.a,"https"))return 443
return 0},
gfc(){return B.a.p(this.a,this.e,this.f)},
gd7(){var s=this.f,r=this.r
return s<r?B.a.p(this.a,s+1,r):""},
geZ(){var s=this.r,r=this.a
return s<r.length?B.a.R(r,s+1):""},
gfd(){var s,r,q=this.e,p=this.f,o=this.a
if(B.a.P(o,"/",q))++q
if(q===p)return B.a0
s=A.c([],t.s)
for(r=q;r<p;++r)if(o.charCodeAt(r)===47){s.push(B.a.p(o,q,r))
q=r+1}s.push(B.a.p(o,q,p))
return A.oH(s,t.N)},
gfi(){if(this.f>=this.r)return B.bt
return new A.bD(A.qv(this.gd7()),t.dw)},
gB(a){var s=this.x
return s==null?this.x=B.a.gB(this.a):s},
M(a,b){if(b==null)return!1
if(this===b)return!0
return t.dD.b(b)&&this.a===b.j(0)},
j(a){return this.a},
$ifZ:1}
A.h9.prototype={}
A.bz.prototype={}
A.kg.prototype={
j(a){return"Promise was rejected with a value of `"+(this.a?"undefined":"null")+"`."}}
A.ny.prototype={
$1(a){var s,r,q,p
if(A.re(a))return a
s=this.a
if(s.A(a))return s.h(0,a)
if(t.f.b(a)){r={}
s.l(0,a,r)
for(s=a.gL(),s=s.gq(s);s.m();){q=s.gn()
r[q]=this.$1(a.h(0,q))}return r}else if(t.hf.b(a)){p=[]
s.l(0,a,p)
B.c.aR(p,J.ou(a,this,t.z))
return p}else return a},
$S:76}
A.nG.prototype={
$1(a){return this.a.aF(a)},
$S:20}
A.nH.prototype={
$1(a){if(a==null)return this.a.bi(new A.kg(a===undefined))
return this.a.bi(a)},
$S:20}
A.lO.prototype={
ks(a){if(a<=0||a>4294967296)throw A.a(A.uK("max must be in range 0 < max \u2264 2^32, was "+a))
return Math.random()*a>>>0}}
A.fe.prototype={}
A.ht.prototype={}
A.ce.prototype={
gk(a){return this.a.gk(0)},
kE(a){var s,r=this.c
if(r<=0)return!0
s=this.dS(r-1)
this.a.bz(a)
return s},
dS(a){var s,r,q
for(s=this.a,r=!1;(s.c-s.b&s.a.length-1)>>>0>a;r=!0){q=s.fl()
A.eM(q.b,q.c,null)}return r}}
A.iB.prototype={
kF(a,b,c){this.a.aw(a,new A.iC()).kE(new A.ht(b,c,$.x))},
ke(a){var s,r,q,p,o,n,m,l="Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (arguments must be a two-element list, channel name and new capacity)",k="Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (arguments must be a two-element list, channel name and flag state)",j=J.tx(B.a4.gaE(a),a.byteOffset,a.byteLength)
if(j[0]===7){s=j[1]
if(s>=254)throw A.a(A.a8("Unrecognized message sent to dev.flutter/channel-buffers (method name too long)"))
r=2+s
q=B.l.aG(B.k.b5(j,2,r))
switch(q){case"resize":if(j[r]!==12)throw A.a(A.a8(l))
p=r+1
if(j[p]<2)throw A.a(A.a8(l));++p
if(j[p]!==7)throw A.a(A.a8("Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (first argument must be a string)"));++p
o=j[p]
if(o>=254)throw A.a(A.a8("Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (channel name must be less than 254 characters long)"));++p
r=p+o
n=B.l.aG(B.k.b5(j,p,r))
if(j[r]!==3)throw A.a(A.a8("Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (second argument must be an integer in the range 0 to 2147483647)"))
this.fm(n,a.getUint32(r+1,B.Q===$.rR()))
break
case"overflow":if(j[r]!==12)throw A.a(A.a8(k))
p=r+1
if(j[p]<2)throw A.a(A.a8(k));++p
if(j[p]!==7)throw A.a(A.a8("Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (first argument must be a string)"));++p
o=j[p]
if(o>=254)throw A.a(A.a8("Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (channel name must be less than 254 characters long)"));++p
r=p+o
B.l.aG(B.k.b5(j,p,r))
r=j[r]
if(r!==1&&r!==2)throw A.a(A.a8("Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (second argument must be a boolean)"))
break
default:throw A.a(A.a8("Unrecognized method '"+q+"' sent to dev.flutter/channel-buffers"))}}else{m=A.c(B.l.aG(j).split("\r"),t.s)
if(m.length===3&&m[0]==="resize")this.fm(m[1],A.co(m[2]))
else throw A.a(A.a8("Unrecognized message "+A.d(m)+" sent to dev.flutter/channel-buffers."))}},
fm(a,b){var s=this.a,r=s.h(0,a)
if(r==null)s.l(0,a,new A.ce(A.dB(b,t.ah),b))
else{r.c=b
r.dS(b)}}}
A.iC.prototype={
$0(){return new A.ce(A.dB(1,t.ah),1)},
$S:104}
A.fI.prototype={
aJ(a,b){return B.d.aJ(this.a,b.gl0())&&B.d.aJ(this.b,b.gl1())},
M(a,b){if(b==null)return!1
return b instanceof A.fI&&b.a===this.a&&b.b===this.b},
gB(a){return A.bx(this.a,this.b,B.i,B.i)},
j(a){return"OffsetBase("+B.d.az(this.a,1)+", "+B.d.az(this.b,1)+")"}}
A.cH.prototype={
M(a,b){if(b==null)return!1
return b instanceof A.cH&&b.a===this.a&&b.b===this.b},
gB(a){return A.bx(this.a,this.b,B.i,B.i)},
j(a){return"Offset("+B.d.az(this.a,1)+", "+B.d.az(this.b,1)+")"}}
A.bi.prototype={
M(a,b){if(b==null)return!1
return b instanceof A.bi&&b.a===this.a&&b.b===this.b},
gB(a){return A.bx(this.a,this.b,B.i,B.i)},
j(a){return"Size("+B.d.az(this.a,1)+", "+B.d.az(this.b,1)+")"}}
A.dx.prototype={
S(){return"KeyEventType."+this.b},
gkn(){switch(this.a){case 0:var s="Key Down"
break
case 1:s="Key Up"
break
case 2:s="Key Repeat"
break
default:s=null}return s}}
A.jK.prototype={
S(){return"KeyEventDeviceType."+this.b}}
A.aq.prototype={
il(){var s=this.e,r=B.b.c8(s,16),q=B.d.eY(s/4294967296)
A:{if(0===q){s=" (Unicode)"
break A}if(1===q){s=" (Unprintable)"
break A}if(2===q){s=" (Flutter)"
break A}if(17===q){s=" (Android)"
break A}if(18===q){s=" (Fuchsia)"
break A}if(19===q){s=" (iOS)"
break A}if(20===q){s=" (macOS)"
break A}if(21===q){s=" (GTK)"
break A}if(22===q){s=" (Windows)"
break A}if(23===q){s=" (Web)"
break A}if(24===q){s=" (GLFW)"
break A}s=""
break A}return"0x"+r+s},
hN(){var s,r=this.f
A:{if(r==null){s="<none>"
break A}if("\n"===r){s='"\\n"'
break A}if("\t"===r){s='"\\t"'
break A}if("\r"===r){s='"\\r"'
break A}if("\b"===r){s='"\\b"'
break A}if("\f"===r){s='"\\f"'
break A}s='"'+r+'"'
break A}return s},
iM(){var s=this.f
if(s==null)return""
return" (0x"+new A.aj(new A.bV(s),new A.jJ(),t.e8.i("aj<y.E,b>")).ag(0," ")+")"},
j(a){var s=this,r=s.b.gkn(),q=B.b.c8(s.d,16),p=s.il(),o=s.hN(),n=s.iM(),m=s.r?", synthesized":""
return"KeyData("+r+", physical: 0x"+q+", logical: "+p+", character: "+o+n+m+")"}}
A.jJ.prototype={
$1(a){return B.a.b0(B.b.c8(a,16),2,"0")},
$S:78}
A.kl.prototype={}
A.b7.prototype={
S(){return"AppLifecycleState."+this.b}}
A.cC.prototype={
gc0(){var s=this.a,r=B.bq.h(0,s)
return r==null?s:r},
gbj(){var s=this.c,r=B.bw.h(0,s)
return r==null?s:r},
M(a,b){var s=this
if(b==null)return!1
if(s===b)return!0
return b instanceof A.cC&&b.gc0()===s.gc0()&&b.b==s.b&&b.gbj()==s.gbj()},
gB(a){return A.bx(this.gc0(),this.b,this.gbj(),B.i)},
j(a){var s=this,r=s.gc0(),q=s.b
if(q!=null&&q.length!==0)r+="_"+q
if(s.c!=null&&s.gbj().length!==0)r+="_"+A.d(s.gbj())
return r.charCodeAt(0)==0?r:r}}
A.cP.prototype={
j(a){return"ViewFocusEvent(viewId: "+this.a+", state: "+this.b.j(0)+", direction: "+this.c.j(0)+")"}}
A.h1.prototype={
S(){return"ViewFocusState."+this.b}}
A.dY.prototype={
S(){return"ViewFocusDirection."+this.b}}
A.bf.prototype={
S(){return"PointerChange."+this.b}}
A.by.prototype={
S(){return"PointerDeviceKind."+this.b}}
A.dN.prototype={
S(){return"PointerSignalKind."+this.b}}
A.cb.prototype={
j(a){return"PointerData(viewId: "+this.a+", x: "+A.d(this.x)+", y: "+A.d(this.y)+")"}}
A.cI.prototype={}
A.iW.prototype={}
A.eW.prototype={
S(){return"Brightness."+this.b}}
A.i8.prototype={
cd(a){var s,r,q,p
if(A.oS(a).gf4())return A.qR(4,a,B.l,!1)
s=this.b
if(s==null){s=v.G
r=s.window.document.querySelector("meta[name=assetBase]")
q=r==null?null:r.content
p=q==null
if(!p)s.window.console.warn("The `assetBase` meta tag is now deprecated.\nUse engineInitializer.initializeEngine(config) instead.\nSee: https://docs.flutter.dev/development/platform-integration/web/initialization")
s=this.b=p?"":q}return A.qR(4,s+"assets/"+a,B.l,!1)}}
A.dc.prototype={
S(){return"BrowserEngine."+this.b}}
A.be.prototype={
S(){return"OperatingSystem."+this.b}}
A.ir.prototype={
gcM(){var s=this.b
return s===$?this.b=v.G.window.navigator.userAgent:s},
ga4(){var s,r,q,p=this,o=p.d
if(o===$){s=v.G.window.navigator.vendor
r=p.gcM()
q=p.jP(s,r.toLowerCase())
p.d!==$&&A.Y()
p.d=q
o=q}r=o
return r},
jP(a,b){if(a==="Google Inc.")return B.w
else if(a==="Apple Computer, Inc.")return B.p
else if(B.a.t(b,"Edg/"))return B.w
else if(a===""&&B.a.t(b,"firefox"))return B.t
A.nF("WARNING: failed to detect current browser engine. Assuming this is a Chromium-compatible browser.")
return B.w},
ga_(){var s,r,q=this,p=q.f
if(p===$){s=q.jQ()
q.f!==$&&A.Y()
q.f=s
p=s}r=p
return r},
jQ(){var s,r,q=v.G,p=q.window
p=p.navigator.platform
p.toString
s=p
if(B.a.E(s,"Mac")){q=q.window
q=q.navigator.maxTouchPoints
q=q==null?null:J.a3(q)
r=q
if((r==null?0:r)>2)return B.o
return B.q}else if(B.a.t(s.toLowerCase(),"iphone")||B.a.t(s.toLowerCase(),"ipad")||B.a.t(s.toLowerCase(),"ipod"))return B.o
else{q=this.gcM()
if(B.a.t(q,"Android"))return B.E
else if(B.a.E(s,"Linux"))return B.A
else if(B.a.E(s,"Win"))return B.F
else return B.a6}}}
A.ne.prototype={
$1(a){return this.fG(a)},
$0(){return this.$1(null)},
fG(a){var s=0,r=A.t(t.H)
var $async$$1=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:s=2
return A.j(A.nu(a),$async$$1)
case 2:return A.q(null,r)}})
return A.r($async$$1,r)},
$S:79}
A.nf.prototype={
$0(){var s=0,r=A.t(t.H),q=this
var $async$$0=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:q.a.$0()
s=2
return A.j(A.pe(),$async$$0)
case 2:q.b.$0()
return A.q(null,r)}})
return A.r($async$$0,r)},
$S:18}
A.kU.prototype={}
A.nC.prototype={
$2(a,b){var s=$.B;(s==null?$.B=new A.S(A.c([],t.P)):s).au("Failed to initialize Domicile",a,b,null)},
$S:80}
A.j1.prototype={
aY(){var s=0,r=A.t(t.H),q=1,p=[],o=this,n,m,l,k,j,i,h,g,f,e
var $async$aY=A.u(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:h=v.G
g=h.document.querySelector('meta[name="api-url"]')
f=g==null?null:g.getAttribute("content")
if(f==null)f=""
g=new A.bt(f,new A.O(A.dg(0,0,!1),0,!1),A.dB(null,t.u))
o.a=g
g.bZ()
g=$.d8()
l=o.a
g.a.l(0,A.as(t.J),l)
l=new A.ia(o.a)
o.b=l
l.bZ()
k=h.document.getElementById("app")
if(k==null){g=h.document.body
g.toString
k=g}k.textContent=""
j=h.window.localStorage.getItem("auth_token")
n=null
s=j!=null&&j.length!==0?2:3
break
case 2:q=5
s=8
return A.j(o.b.bt(),$async$aY)
case 8:n=b
q=1
s=7
break
case 5:q=4
e=p.pop()
h=h.window
m=h.localStorage.getItem("current_user")
if(m!=null)n=t.a.a(B.e.X(m,null))
s=7
break
case 4:s=1
break
case 7:case 3:s=9
return A.j(o.bH(),$async$aY)
case 9:s=n==null?10:12
break
case 10:o.iT(k)
s=11
break
case 12:s=13
return A.j(o.bd(k,n),$async$aY)
case 13:case 11:return A.q(null,r)
case 1:return A.p(p.at(-1),r)}})
return A.r($async$aY,r)},
bH(){var s=0,r=A.t(t.H),q=1,p=[],o=this,n,m,l,k,j,i,h,g
var $async$bH=A.u(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:q=3
j=o.a
j===$&&A.K()
s=6
return A.j(j.aj("/site-config"),$async$bH)
case 6:n=b
j=t.f
m=j.b(J.a2(n,"site"))?j.a(J.a2(n,"site")).Y(0,t.N,t.z):B.z
j=J.a2(m,"name")
i=j==null?J.a2(n,"name"):j
l=i==null?J.a2(n,"title"):i
if(typeof l=="string"&&l.length!==0)o.c=l
k=new A.j2(n,m)
o.d=k.$1("village")
o.e=k.$1("social")
q=1
s=5
break
case 3:q=2
g=p.pop()
s=5
break
case 2:s=1
break
case 5:return A.q(null,r)
case 1:return A.p(p.at(-1),r)}})
return A.r($async$bH,r)},
b9(a,b,c){var s=v.G.document.createElement(a)
if(b!=null)s.className=b
if(c!=null)s.textContent=c
return s},
hL(a,b){return this.b9(a,b,null)},
al(a){return this.b9(a,null,null)},
aD(a,b){return this.b9(a,null,b)},
iT(a){var s,r,q=this,p=q.al("div")
p.style.cssText="max-width:520px;margin:12vh auto;padding:0 1.5rem;text-align:center;font-family:system-ui,sans-serif;"
s=q.aD("h1",q.c)
s.style.cssText="font-size:1.6rem;margin-bottom:0.5rem;"
p.append(s)
s=q.aD("p","Member space \u2014 sign in to manage your account, notifications, and bookings.")
s.style.cssText="opacity:0.7;margin-bottom:1.5rem;"
p.append(s)
r=q.b9("button","trellis-btn","Sign in")
A.ar(r,"click",new A.j3(),!1)
p.append(r)
a.append(p)},
bd(a,b){return this.iW(a,b)},
iW(b9,c0){var s=0,r=A.t(t.H),q=this,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8
var $async$bd=A.u(function(c2,c3){if(c2===1)return A.p(c3,r)
for(;;)switch(s){case 0:b7=A.aJ(c0.h(0,"name"))
if(b7==null)b7="Member"
j=$.aC()
i=q.hL("div","domicile-wrap")
i.style.cssText="max-width:960px;margin:0 auto;padding:2rem 1.5rem 4rem;font-family:system-ui,sans-serif;"
p=i
h=q.al("header")
h.style.cssText="display:flex;align-items:center;justify-content:space-between;gap:1rem;flex-wrap:wrap;margin-bottom:1.5rem;"
g=q.al("div")
f=q.aD("strong","Member space")
f.style.cssText="font-size:1.25rem;"
g.append(f)
f=q.aD("span"," "+q.c)
f.style.cssText="opacity:0.6;font-size:0.9rem;"
g.append(f)
e=q.al("nav")
e.style.cssText="display:flex;gap:1rem;font-size:0.9rem;flex-wrap:wrap;"
f=A.c([B.bP],t.eZ)
if(q.d)f.push(B.bN)
if(q.e)f.push(B.bO)
for(d=f.length,c=0;c<f.length;f.length===d||(0,A.M)(f),++c){b=f[c]
a=q.aD("a",b.a)
a.href=b.b
a.style.cssText="color:inherit;text-decoration:none;opacity:0.85;"
e.append(a)}h.append(g)
h.append(e)
p.append(h)
a0=q.al("p")
a0.style.cssText="font-size:0.95rem;opacity:0.8;margin:0 0 0.5rem;"
a0.textContent="Signed in as "+b7+"."
p.append(a0)
a1=q.al("div")
a1.className="domicile-apps"
a1.style.cssText="display:flex;gap:1.25rem;font-size:0.9rem;margin-bottom:2rem;flex-wrap:wrap;"
a2=q.al("span")
a2.setAttribute("data-bind","apps")
a2.hidden=!0
a1.append(a2)
a3=A.c([],t.O)
a4=q.aD("span","No workspaces available.")
a4.style.cssText="opacity:0.6;"
f=j.a
f===$&&A.K()
f.f.l(0,"apps",new A.j4(a3,a4,a1))
p.append(a1)
s=2
return A.j(j.ca(),$async$bd)
case 2:a5=c3
a6=$.rP()
o=0
d=J.ah(a5),a7=t.N,a8=t.z,a9=t.f,b0=t.P
case 3:if(!d.m()){s=4
break}b1=d.gn()
b2=b1.h(0,"id")
n=J.A(b2==null?"":b2)
m=B.bv.h(0,n)
if(J.a9(n)===0||m==null){s=3
break}b3=b1.h(0,"requires")
b8=a9.b(b3)
if(b8){s=5
break}else c3=b8
s=6
break
case 5:s=7
return A.j(a6.bW(b3.Y(0,a7,a8)),$async$bd)
case 7:c3=!c3
case 6:if(c3){s=3
break}b2=A.d(n)
b1=b1.h(0,"label")
l=new A.cL("domicile-"+b2,B.bQ,A.ai(["title",J.A(b1==null?n:b1)],a7,a8),B.z)
try{p.append(m.$2(l,null));++o}catch(c1){k=A.Q(c1)
b1=A.d(n)
b2=$.B
if(b2==null)b2=$.B=new A.S(A.c([],b0))
if(b2.a<=3)b2.aP("ERROR",'domicile view "'+b1+'" failed to render',k,null,null)}s=3
break
case 4:if(J.k(o,0)){d=q.aD("p","No member views are configured for this site yet.")
d.style.cssText="opacity:0.7;"
p.append(d)}b5=q.al("div")
b5.style.cssText="margin-top:2.5rem;text-align:center;"
b6=q.b9("button","trellis-btn","Sign out")
A.ar(b6,"click",new A.j5(q),!1)
b5.append(b6)
p.append(b5)
b9.append(p)
f.fM(b9)
f.fV(B.aF)
return A.q(null,r)}})
return A.r($async$bd,r)}}
A.j2.prototype={
$1(a){var s=this.a.h(0,a),r=s==null?this.b.h(0,a):s
return J.k(r,!0)||J.k(r,"true")||J.k(r,1)},
$S:81}
A.j3.prototype={
$1(a){var s,r=v.G
r.window.__trellisPostAuthNext=r.window.location.pathname
s=r.document.getElementById("login-modal")
if(s!=null)s.remove()
r=r.document.body
if(r!=null)r.append(A.xS(B.a1))
return null},
$S:1}
A.j4.prototype={
$1(a){var s,r,q,p,o
for(s=this.a,r=s.length,q=0;q<s.length;s.length===r||(0,A.M)(s),++q)s[q].remove()
B.c.I(s)
r=this.b
r.remove()
p=this.c
o=new A.j6(a,s,p)
o.$2("dashboard","Dashboard")
o.$2("office","Office")
o.$2("site","Site")
if(s.length===0)p.append(r)},
$S:2}
A.j6.prototype={
$2(a,b){var s,r,q,p=this.a.h(0,a)
if(!t.f.b(p))return
if(!J.k(p.h(0,"available"),!0))return
s=p.h(0,"href")
r=J.A(s==null?"":s)
if(r.length===0)return
q=v.G.document.createElement("a")
q.className="domicile-app-link"
q.href=r
q.textContent=b
q.style.cssText="color:inherit;text-decoration:none;border-bottom:1px solid rgba(128,128,128,0.4);padding-bottom:1px;"
this.b.push(q)
this.c.append(q)},
$S:83}
A.j5.prototype={
$1(a){return this.fD(a)},
fD(a){var s=0,r=A.t(t.H),q=this,p
var $async$$1=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:p=q.a.b
p===$&&A.K()
s=2
return A.j(p.c1(),$async$$1)
case 2:v.G.window.location.href="/"
return A.q(null,r)}})
return A.r($async$$1,r)},
$S:11}
A.S.prototype={
fQ(a){var s,r,q
this.a=a
B.c.I($.pl().a)
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.M)(s),++q)s[q].kw()},
aq(a,b,c,d){if(this.a<=0)this.aP("DEBUG",a,b,c,d)},
aX(a,b,c,d){if(this.a<=1)this.aP("INFO",a,b,c,d)},
au(a,b,c,d){if(this.a<=3)this.aP("ERROR",a,b,c,d)},
aP(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i=new A.O(Date.now(),0,!1).fs()
A.nF("[Trellis] ["+i+"] ["+a+"] "+b)
s=c==null
if(!s)A.nF("  Error: "+A.d(c))
r=d==null
if(!r)A.nF("  Stack trace: "+d.j(0))
s=s?null:J.A(c)
q=new A.dD(i,a,b,e,s,r?null:d.j(0))
s=$.pl()
p=s.a
p.push(q)
r=p.length
if(r>1000)B.c.b1(p,0,r-1000)
s.b.v(0,q)
for(s=this.b,r=s.length,p=t.K,o=t.X,n=v.G,m=0;m<s.length;s.length===r||(0,A.M)(s),++m){l=s[m]
l.j6(q.fu())
k=l.a
if(k===$){j=new n.BroadcastChannel("trellis:logger_stream")
l.a!==$&&A.Y()
l.a=j
k=j}k.postMessage(A.a0(A.uq(q.fu(),p,o)))}}}
A.kA.prototype={
dg(a){var s=this.a
if(s.a<=2)s.aP("WARN",a,null,null,this.b)
return null}}
A.ia.prototype={
c1(){var s=0,r=A.t(t.H),q=1,p=[],o=[],n=this,m,l
var $async$c1=A.u(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:q=3
s=6
return A.j(n.a.kz("/auth/logout"),$async$c1)
case 6:o.push(5)
s=4
break
case 3:q=2
l=p.pop()
o.push(5)
s=4
break
case 2:o=[1]
case 4:q=1
n.eM()
s=o.pop()
break
case 5:return A.q(null,r)
case 1:return A.p(p.at(-1),r)}})
return A.r($async$c1,r)},
eM(){this.b=null
this.a.eN()
var s=v.G.window.localStorage
s.removeItem("current_user")
s.removeItem("p2p_token")},
bt(){var s=0,r=A.t(t.a),q,p=2,o=[],n=this,m,l,k,j,i,h,g
var $async$bt=A.u(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:p=4
s=7
return A.j(n.a.aI("/auth/me"),$async$bt)
case 7:m=b
l=B.e.X(m,null)
i=t.a.a(l)
n.b=i
k=v.G.window.localStorage
k.setItem("current_user",B.e.ar(i,null))
q=l
s=1
break
p=2
s=6
break
case 4:p=3
g=o.pop()
j=A.Q(g)
i=A.a8("Failed to get current user: "+A.d(j))
throw A.a(i)
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bt,r)},
bZ(){var s,r=this.a
r.bZ()
s=v.G.window.localStorage.getItem("current_user")
if(s!=null)this.b=t.a.a(B.e.X(s,null))
if(r.d==null)r.d=new A.ib(this)}}
A.ib.prototype={
$0(){var s,r=this.a,q=r.a.b!=null||r.b!=null
r.eM()
r=v.G
s=r.window.location.pathname
if(q&&B.a.E(s,"/dashboard"))r.window.location.href="/dashboard"},
$S:0}
A.ie.prototype={
h4(a,b,c){var s=$.pm()
new A.P(s,A.n(s).i("P<1>")).a5(new A.il(this))},
fM(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
this.kD()
s=a.querySelectorAll("[data-bind]")
for(r=this.d,q=t.O,p=t.m,o=0;o<s.length;++o){n=s.item(o)
if(!p.b(n))continue
m=n.getAttribute("data-bind")
if(m==null)m=""
for(l=B.a.fU(m,A.fR("\\s+",!1)),k=l.length,j=0;j<l.length;l.length===k||(0,A.M)(l),++j){i=l[j]
if(i.length===0)continue
h=r.h(0,i)
if(h==null){h=A.c([],q)
r.l(0,i,h)}g=J.at(h)
if(!g.t(h,n))g.v(h,n)}}return r.a},
kD(){this.d.a6(0,new A.io())
this.y.a6(0,new A.ip())},
bf(a){return this.j8(a)},
j8(a){var s=0,r=A.t(t.H),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d
var $async$bf=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:f=n.d
e=A.ur(t.N)
e.aR(0,new A.U(f,A.n(f).i("U<1>")))
f=n.e
e.aR(0,new A.U(f,A.n(f).i("U<1>")))
m=e
if(m.a===0){s=1
break}for(f=m,f=A.qy(f,f.r,A.n(f).c),e=n.r,j=f.$ti.c;f.m();){i=f.d
e.h(0,i==null?j.a(i):i)}h=!1
if(!a)if(n.at!=null){f=Date.now()
e=n.at
e.toString
f=new A.O(f,0,!1).aH(e).a<2e6&&J.ty(m,n.x.geQ())
h=f}if(h){n.bN(n.x)
s=1
break}p=4
s=7
return A.j(n.a.$1(m),$async$bf)
case 7:l=c
J.tz(l,new A.ii(n))
n.at=new A.O(Date.now(),0,!1)
n.bN(l)
p=2
s=6
break
case 4:p=3
d=o.pop()
k=A.Q(d)
$.pu().dg("bind refresh failed: "+A.d(k))
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bf,r)},
bN(a){a.J(0,new A.ik(this))},
iU(a,b){var s,r,q,p,o,n,m,l,k,j,i
if(b==null)return""
if(typeof b=="string"||typeof b=="number"||A.hI(b))return A.d(b)
s=t.f
if(s.b(b)){r=b.h(0,"template")
q=b.h(0,"rows")
if(q==null)q=b.h(0,"data")
if(typeof r=="string"&&t.j.b(q)){this.jm(r)
p=new A.a_("")
for(o=J.an(q),n=o.gq(q),m=t.N,l=t.z,k=0;n.m();){j=n.gn()
if(s.b(j)){i=A.uY(r,j.Y(0,m,l))
if(i!=null){p.a+=i;++k}}}if(o.gF(q)&&k===0)return null
s=p.a
return s.charCodeAt(0)==0?s:s}if(b.h(0,"html")!=null)return A.d(b.h(0,"html"))
if(b.h(0,"value")!=null)return A.d(b.h(0,"value"))}$.pu().dg('bind "'+a+'": unhandled payload '+A.d(b))
return null},
jm(a){var s
if(this.Q.t(0,a)||!this.z.v(0,a))return
s=new A.kR()
s.a=$.d8().bs(t.J)
s.d_(a).ai(new A.ij(this,a),t.H)},
iY(a,b,c){var s
if(!a.classList.contains("trellis-bind-loaded"))a.classList.add("trellis-bind-loaded")
s=this.ax.ks(250)
if(s===0)this.ey(a,b,c)
else A.aT(A.fb(0,s),new A.ih(this,a,b,c))},
ey(a,b,c){var s,r,q=this
if(!a.isConnected)return
s=a.tagName.toUpperCase()
if(s==="INPUT"||s==="TEXTAREA"||s==="SELECT"){if(!J.k(a.value,b)){a.value=b
q.cw(a)}return}if(c){r=q.y
if(r.h(0,a)===b)return
if(!J.k(a.innerHTML,b)){a.innerHTML=b
q.cw(a)}r.l(0,a,b)}else{r=q.y
if(r.h(0,a)===b)return
if(!J.k(a.textContent,b)){a.textContent=b
q.cw(a)}r.l(0,a,b)}},
cw(a){a.classList.add("trellis-bind-flash")
A.aT(B.aG,new A.ig(a))},
fV(a){var s=this,r=s.ay
if(r!=null)r.a2()
s.ay=null
s.ay=A.uZ(a,new A.iq(s))}}
A.il.prototype={
$1(a){var s=this.a
return s.bN(s.x)},
$S:31}
A.io.prototype={
$2(a,b){var s=J.an(b)
s.a6(b,new A.im())
return s.gu(b)},
$S:85}
A.im.prototype={
$1(a){return!a.isConnected},
$S:86}
A.ip.prototype={
$2(a,b){return!a.isConnected},
$S:87}
A.ii.prototype={
$2(a,b){this.a.x.l(0,a,b)
return b},
$S:23}
A.ik.prototype={
$2(a,b){var s,r,q,p,o,n,m,l=this.a
l.x.l(0,a,b)
l.e.h(0,a)
s=l.f.h(0,a)
if(s!=null&&t.f.b(b)){s.$1(b.Y(0,t.N,t.z))
return}r=l.d.h(0,a)
if(r==null||J.ot(r))return
l.r.h(0,a)
q=l.iU(a,b)
if(q==null)return
p=t.f.b(b)&&b.h(0,"template")!=null
o=A.aQ(r,t.m)
n=o.length
m=0
for(;m<o.length;o.length===n||(0,A.M)(o),++m)l.iY(o[m],q,p)},
$S:23}
A.ij.prototype={
$1(a){var s=this.a,r=this.b
s.z.C(0,r)
s.Q.v(0,r)
s.bN(s.x)},
$S:89}
A.ih.prototype={
$0(){var s=this
return s.a.ey(s.b,s.c,s.d)},
$S:0}
A.ig.prototype={
$0(){var s=this.a
if(s.isConnected)s.classList.remove("trellis-bind-flash")},
$S:0}
A.iq.prototype={
$1(a){if(v.G.document.hidden)return
this.a.bf(!1)},
$S:90}
A.iS.prototype={
bW(a){return this.k5(a)},
k5(a1){var s=0,r=A.t(t.y),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
var $async$bW=A.u(function(a2,a3){if(a2===1){o.push(a3)
s=p}for(;;)switch(s){case 0:c=A.d(a1.h(0,"endpoint"))
b=a1.h(0,"path")
a=c+"|"+A.d(b==null?"":b)+"|"+A.d(a1.h(0,"expect"))
c=n.a
h=c.h(0,a)
if(h!=null&&new A.O(Date.now(),0,!1).aH(h.a).a<3e7){q=h.b
s=1
break}n.jn()
m=!1
b=a1.h(0,"endpoint")
g=b==null?null:J.A(b)
l=g==null?"":g
s=J.a9(l)!==0?3:4
break
case 3:p=6
k=$.d8().bs(t.J)
s=9
return A.j(k.aI(l),$async$bW)
case 9:j=a3
m=n.iq(j,a1)
p=2
s=8
break
case 6:p=5
a0=o.pop()
i=A.Q(a0)
b=A.d(l)
e=A.d(i)
d=$.B
if(d==null)d=$.B=new A.S(A.c([],t.P))
d.aq("Dependency check failed ("+b+"): "+e,null,null,null)
m=!1
s=8
break
case 5:s=2
break
case 8:case 4:b=m
c.l(0,a,new A.hq(new A.O(Date.now(),0,!1),b))
q=m
s=1
break
case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bW,r)},
iq(a,b){var s,r,q,p,o,n,m,l,k=b.h(0,"path"),j=k==null?null:J.A(k),i=j!=null&&j.length!==0,h=b.A("expect")
if(!i&&!h)return!0
s=null
try{s=B.e.X(a,null)}catch(r){return!1}q=s
if(i){k=t.f
if(!k.b(q))return!1
for(p=j.split("."),o=p.length,n=0;n<o;++n){m=p[n]
if(!k.b(q)||!q.A(m))return!1
q=q.h(0,m)}}l=!h||b.h(0,"expect")
if(J.k(l,"nonempty"))return this.ih(q)
return this.im(q,l)},
ih(a){if(t.j.b(a))return J.hR(a)
if(t.f.b(a))return a.gF(a)
if(typeof a=="string")return a.length!==0
return typeof a=="number"},
im(a,b){if(typeof a=="number"&&typeof b=="number")return a===b
return J.k(a,b)},
jn(){var s,r,q,p,o,n
if(this.b)return
this.b=!0
s=null
try{s=$.d8().bs(t.fp)}catch(r){return}if(!s.gl5())return
q=A.qt().gbX()
for(p=["content-updates."+q,"site-updates."+q,"social-updates."+q,"orgs-updates."+q,"village-updates."+q],o=0;o<5;++o){n=p[o]
s.kZ(n)}s.gl4().a5(new A.iT(this))}}
A.iT.prototype={
$1(a){var s=a.event
s.j(0)},
$S:2}
A.fa.prototype={
gaU(){var s,r=this.b
if(r!=null)return r
try{r=$.d8().bs(t.J)
this.b=r
return r}catch(s){return null}},
bB(a){return this.hR(a)},
hR(a){var s=0,r=A.t(t.a),q,p=this,o,n
var $async$bB=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:n=p.gaU()
if(n==null)throw A.a(A.az("No ApiClient available for the domicile bind channel"))
s=3
return A.j(n.aj("/domicile/bind?keys="+a.ag(0,",")),$async$bB)
case 3:o=c.h(0,"bind_data")
if(t.f.b(o)){q=o.Y(0,t.N,t.z)
s=1
break}throw A.a(A.az("bind channel returned no bind_data"))
case 1:return A.q(q,r)}})
return A.r($async$bB,r)},
bE(){var s=0,r=A.t(t.c9),q,p=2,o=[],n=this,m,l,k,j,i,h,g
var $async$bE=A.u(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:h=n.gaU()
if(h==null){q=null
s=1
break}p=4
s=7
return A.j(h.aj("/site-config"),$async$bE)
case 7:m=b
k=J.a2(m,"domicile")
if(k==null){j=t.f
k=j.b(J.a2(m,"site"))?j.a(J.a2(m,"site")).h(0,"domicile"):null}l=k
if(t.f.b(l))n.c=l.Y(0,t.N,t.z)
p=2
s=6
break
case 4:p=3
g=o.pop()
s=6
break
case 3:s=2
break
case 6:q=n.c
s=1
break
case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bE,r)},
ca(){var s=0,r=A.t(t.fO),q,p=this,o,n,m,l,k,j,i,h
var $async$ca=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:k=p.d
s=3
return A.j(k==null?p.d=p.bE():k,$async$ca)
case 3:j=b
i=A.c([],t.c7)
h=j==null?null:j.h(0,"views")
if(t.j.b(h))for(k=J.ah(h),o=t.f,n=t.N,m=t.z;k.m();){l=k.gn()
if(o.b(l))i.push(l.Y(0,n,m))
else if(typeof l=="string"&&l.length!==0)i.push(A.ai(["id",l],n,m))}q=i
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$ca,r)},
c5(a){var s=this.a
s===$&&A.K()
s.x.C(0,a)
return s.bf(!0)}}
A.kG.prototype={
bs(a){var s=this.a.h(0,A.as(a))
if(s==null)throw A.a(A.az("Service Locator: No instance registered for type "+A.as(a).j(0)+". Make sure it is initialized in main.dart."))
return a.a(s)}}
A.cL.prototype={
dd(){var s=this,r=A.i(t.N,t.z)
r.l(0,"id",s.a)
r.l(0,"type",s.b.b)
r.l(0,"config",s.c)
r.l(0,"content",s.d)
return r}}
A.kB.prototype={
S(){return"SectionType."+this.b},
j(a){return this.b}}
A.k1.prototype={}
A.dD.prototype={
fu(){var s,r=this,q=A.i(t.N,t.z)
q.l(0,"timestamp",r.a)
q.l(0,"level",r.b)
q.l(0,"message",r.c)
s=r.d
if(s!=null)q.l(0,"source",s)
s=r.e
if(s!=null)q.l(0,"error",s)
s=r.f
if(s!=null)q.l(0,"stack_trace",s)
return q}}
A.bF.prototype={
bm(a){var s,r,q,p,o,n,m,l,k,j=this
if(a==="this"||a===".")return j.a
s=a.split(".")
r=j.a
for(q=s.length,p=t.j,o=t.f,n=0;n<q;++n){m=s[n]
if(o.b(r)&&r.A(m))r=r.h(0,m)
else{l=p.b(r)
if(l&&m==="length")r=J.a9(r)
else if(l&&A.ws(m)){k=A.co(m)
if(k<0||k>=J.a9(r)){q=j.b
return q==null?null:q.bm(a)}r=J.a2(r,k)}else{q=j.b
return q==null?null:q.bm(a)}}}return r}}
A.mX.prototype={
$1(a){return a>=48&&a<=57},
$S:92}
A.ck.prototype={}
A.bI.prototype={}
A.eF.prototype={}
A.cX.prototype={}
A.eq.prototype={}
A.m7.prototype={
bI(a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=this,a4=null,a5=A.c([],t.q)
for(s=a3.a,r=s.length,q=a7!=null,p=t.N,o=a6;n=o<r,n;){m=B.a.aW(s,"{{",o)
if(m===-1){if(n)a5.push(new A.bI(B.a.R(s,o)))
return new A.bq(a5,a4)}if(m>o)a5.push(new A.bI(B.a.p(s,o,m)))
n=$.t5()
l=B.a.R(s,m)
k=n.eX(l)
if(k==null){a5.push(new A.bI(l))
return new A.bq(a5,a4)}n=k.b
l=n[1]
j=n[2]
i=B.a.a3(j==null?"":j)
h=m+n[0].length
if(B.a.E(i,"!")){o=h
continue}if(i==="else"&&q)return new A.bq(a5,new A.eq(!0,h))
if(B.a.E(i,"#")){g=a3.iZ(B.a.a3(B.a.R(i,1)))
f=g.a
e=g.b
d=f==="if"?A.oG([f,e],p):A.oG([f,e],p)
c=a3.bI(h,d)
n=c.b
l=n==null
b=l?a4:n.c
if(b==null)b=r
if(!l&&n.b){a=a3.bI(b,d)
a0=a.a
n=a.b
b=n==null?a4:n.c
if(b==null)b=r
a1=a3.ip(b,d)
if(a1!=null)b=a1}else a0=a4
a5.push(new A.cX(f,e,c.a,a0))
o=b
continue}if(B.a.E(i,"^")){e=B.a.a3(B.a.R(i,1))
if(q&&a7.t(0,e))return new A.bq(a5,new A.eq(!0,h))
a2=a3.bI(h,A.oG([e],p))
a5.push(new A.cX("if",e,B.bn,a2.a))
n=a2.b
o=n==null?a4:n.c
if(o==null)o=r
continue}if(B.a.E(i,"/")){e=B.a.a3(B.a.R(i,1))
if(q&&a7.t(0,e))return new A.bq(a5,new A.eq(!1,h))
a5.push(new A.bI(B.a.p(s,m,h)))
o=h
continue}a5.push(new A.eF(i,l!=null))
o=h}return new A.bq(a5,a4)},
ip(a,b){var s,r,q=this.a
if(!B.a.P(q,"{{/",a))return null
s=a+3
r=B.a.aW(q,"}}",s)
if(r===-1)return null
return b.t(0,B.a.a3(B.a.p(q,s,r)))?r+2:null},
iZ(a){if(B.a.E(a,"each "))return new A.aG("each",B.a.a3(B.a.R(a,5)))
if(B.a.E(a,"ifeq "))return new A.aG("ifeq",B.a.a3(B.a.R(a,5)))
if(B.a.E(a,"if "))return new A.aG("if",B.a.a3(B.a.R(a,3)))
return new A.aG("if",a)},
ae(a,b){var s,r,q,p,o,n,m,l,k=new A.a_("")
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.M)(a),++r){q=a[r]
p=q instanceof A.bI
o=p?q.a:null
if(p){p=A.d(o)
k.a+=p
continue}p=q instanceof A.eF
if(p){n=q.a
m=q.b}else{n=null
m=null}if(p){l=b.bm(n)
if(m)p=A.p6(l)
else{p=A.p6(l)
p=A.eO(p,"&","&amp;")
p=A.eO(p,"<","&lt;")
p=A.eO(p,">","&gt;")
p=A.eO(p,'"',"&quot;")
p=A.eO(p,"'","&#39;")}k.a+=p
continue}if(q instanceof A.cX){p=this.iV(q,b)
k.a+=p}}s=k.a
return s.charCodeAt(0)==0?s:s},
iV(a,b){var s,r,q,p,o,n,m,l,k,j,i=this,h=a.a
if(h==="ifeq"){h=a.b
s=B.a.bY(h," ")
r=s<0
q=b.bm(r?h:B.a.p(h,0,s))
p=r?"":B.a.a3(B.a.R(h,s+1))
if(A.p6(q)===p)return i.ae(a.c,b)
h=a.d
return h!=null?i.ae(h,b):""}o=b.bm(a.b)
if(h==="each"){n=t.j.b(o)?o:B.n
h=J.at(n)
if(h.gu(n)){h=a.d
return h!=null?i.ae(h,b):""}for(r=t.N,m=t.K,l=a.c,k=0,j="";k<h.gk(n);++k)j+=i.ae(l,new A.bF(h.h(n,k),new A.bF(A.ai(["@index",k,"@first",k===0,"@last",k===h.gk(n)-1],r,m),b)))
return j.charCodeAt(0)==0?j:j}if(!A.wT(o)){h=a.d
return h!=null?i.ae(h,b):""}if(t.j.b(o)){for(h=J.at(o),r=a.c,m=t.N,l=t.K,k=0,j="";k<h.gk(o);++k)j+=i.ae(r,new A.bF(h.h(o,k),new A.bF(A.ai(["@index",k,"@first",k===0,"@last",k===h.gk(o)-1],m,l),b)))
return j.charCodeAt(0)==0?j:j}if(t.f.b(o))return i.ae(a.c,new A.bF(o,b))
return i.ae(a.c,b)}}
A.l3.prototype={
j(a){return"UnauthorizedException: "+this.a}}
A.bt.prototype={
bZ(){var s=v.G.window.localStorage
this.b=s.getItem("auth_token")
this.c=s.getItem("refresh_token")},
fg(a,b){var s=v.G.window.localStorage
if(a!=null){this.b=a
s.setItem("auth_token",a)}if(b!=null){this.c=b
s.setItem("refresh_token",b)}},
eN(){this.c=this.b=null
var s=v.G.window.localStorage
s.removeItem("auth_token")
s.removeItem("refresh_token")},
ao(a,b,c){var s=!0
return this.io(a,b,c)},
e7(a,b){return this.ao(a,b,null)},
io(a,b,c){var s=0,r=A.t(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$ao=A.u(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:i=!0
p=4
s=7
return A.j(n.cI(a,b,c),$async$ao)
case 7:k=e
q=k
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
k=A.Q(h)
s=k instanceof A.hh?8:10
break
case 8:m=k
s=m.a===401&&i?11:12
break
case 11:s=13
return A.j(n.hp(),$async$ao)
case 13:l=e
s=l?14:15
break
case 14:s=16
return A.j(n.cI(a,b,c),$async$ao)
case 16:q=e
s=1
break
case 15:k=n.d
if(k!=null)k.$0()
throw A.a(new A.l3(m.b))
case 12:throw A.a(A.a8("HTTP "+m.a+": "+m.b))
s=9
break
case 10:throw h
case 9:s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$ao,r)},
cI(a,b,c){return this.bg(new A.hZ(this,a,b,c),t.N)},
iN(a,b){return this.cI(a,b,null)},
cH(){var s,r,q=this,p=q.w
for(;;){if(!(!p.gu(0)&&q.f<4))break
s=Date.now()
r=q.r
s=A.fb(0-r.b,s-r.a).a
if(s<4e4){A.aT(new A.aD(4e4-s),q.giL())
return}++q.f
q.r=new A.O(Date.now(),0,!1)
p.fl().bR()}},
bg(a,b){return this.j9(a,b,b)},
j9(a,b,c){var s=0,r=A.t(c),q,p=2,o=[],n=[],m=this,l
var $async$bg=A.u(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:l=new A.C($.x,t.D)
m.w.bz(new A.aA(l,t.h))
m.cH()
s=3
return A.j(l,$async$bg)
case 3:p=4
s=7
return A.j(a.$0(),$async$bg)
case 7:l=e
q=l
n=[1]
s=5
break
n.push(6)
s=5
break
case 4:n=[2]
case 5:p=2;--m.f
m.cH()
s=n.pop()
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bg,r)},
iO(a,b,c){var s,r=new A.C($.x,t.cK),q=new A.aA(r,t.ei),p=new v.G.XMLHttpRequest()
p.open(a,b)
p.timeout=3e4
p.setRequestHeader("Accept","application/json")
s=this.b
if(s!=null)p.setRequestHeader("Authorization","Bearer "+s)
s=c!=null
if(s)p.setRequestHeader("Content-Type","application/json")
p.onload=A.aK(new A.hW(p,b,q))
p.onerror=A.aK(new A.hX(b,q))
p.ontimeout=A.aK(new A.hY(b,q))
if(s)p.send(B.e.ar(c,null))
else p.send()
return r},
hp(){var s,r=this.e
if(r!=null)return r.a
r=new A.C($.x,t.ek)
s=new A.aA(r,t.co)
this.e=s
new A.hV(this,s).$0()
return r},
aI(a){return this.fJ(a)},
fJ(a){var s=0,r=A.t(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$aI=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.B
if(i==null)i=$.B=new A.S(A.c([],t.P))
i.aq("API Request: GET "+j,null,null,null)
p=4
s=7
return A.j(n.e7("GET",j),$async$aI)
case 7:i=c
q=i
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
m=A.Q(h)
l=A.aM(h)
i=$.d7()
i.a.au("GET request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$aI,r)},
av(a,b){return this.kA(a,b)},
kz(a){return this.av(a,null)},
kA(a,b){var s=0,r=A.t(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$av=A.u(function(c,d){if(c===1){o.push(d)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.B
if(i==null)i=$.B=new A.S(A.c([],t.P))
i.aq("API Request: POST "+j,null,null,null)
p=4
s=7
return A.j(n.ao("POST",j,b),$async$av)
case 7:i=d
q=i
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
m=A.Q(h)
l=A.aM(h)
i=$.d7()
i.a.au("POST request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$av,r)},
c2(a,b){return this.kG(a,b)},
kG(a,b){var s=0,r=A.t(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$c2=A.u(function(c,d){if(c===1){o.push(d)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.B
if(i==null)i=$.B=new A.S(A.c([],t.P))
i.aq("API Request: PUT "+j,null,null,null)
p=4
s=7
return A.j(n.ao("PUT",j,b),$async$c2)
case 7:i=d
q=i
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
m=A.Q(h)
l=A.aM(h)
i=$.d7()
i.a.au("PUT request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$c2,r)},
bT(a){return this.jO(a)},
jO(a){var s=0,r=A.t(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$bT=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.B
if(i==null)i=$.B=new A.S(A.c([],t.P))
i.aq("API Request: DELETE "+j,null,null,null)
p=4
s=7
return A.j(n.e7("DELETE",j),$async$bT)
case 7:i=c
q=i
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
m=A.Q(h)
l=A.aM(h)
i=$.d7()
i.a.au("DELETE request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bT,r)},
aj(a){return this.fK(a)},
fK(a){var s=0,r=A.t(t.a),q,p=this,o,n
var $async$aj=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:o=t.a
n=B.e
s=3
return A.j(p.aI(a),$async$aj)
case 3:q=o.a(n.X(c,null))
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$aj,r)},
bo(a,b){return this.kB(a,b)},
kB(a,b){var s=0,r=A.t(t.a),q,p=this,o,n,m
var $async$bo=A.u(function(c,d){if(c===1)return A.p(d,r)
for(;;)switch(s){case 0:n=t.a
m=B.e
s=3
return A.j(p.av(a,b),$async$bo)
case 3:o=n.a(m.X(d,null))
if(typeof o.h(0,"token")=="string"&&typeof o.h(0,"refresh_token")=="string"){p.fg(A.aI(o.h(0,"token")),A.aI(o.h(0,"refresh_token")))
if(t.f.b(o.h(0,"user")))v.G.window.localStorage.setItem("current_user",B.e.ar(o.h(0,"user"),null))}q=o
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$bo,r)},
c3(a,b){return this.kH(a,b)},
kH(a,b){var s=0,r=A.t(t.a),q,p=this,o,n
var $async$c3=A.u(function(c,d){if(c===1)return A.p(d,r)
for(;;)switch(s){case 0:o=t.a
n=B.e
s=3
return A.j(p.c2(a,b),$async$c3)
case 3:q=o.a(n.X(d,null))
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$c3,r)}}
A.hZ.prototype={
$0(){var s=this
return s.a.iO(s.b,s.c,s.d)},
$S:93}
A.hW.prototype={
$1(a){var s,r=this.a,q=r.status,p=$.B
if(p==null)p=$.B=new A.S(A.c([],t.P))
p.aq("API Response: "+this.b+" (status: "+A.d(q)+")",null,null,null)
p=q>=200&&q<300
s=this.c
if(p)s.aF(r.responseText)
else s.bi(new A.hh(q,r.responseText))},
$S:4}
A.hX.prototype={
$1(a){var s=$.B
if(s==null)s=$.B=new A.S(A.c([],t.P))
s.aq("API Response: "+this.a+" (status: 500)","Network request failed entirely",null,null)
this.b.bi(new A.ec("Network error occurred on target endpoint context"))},
$S:4}
A.hY.prototype={
$1(a){var s=$.B
if(s==null)s=$.B=new A.S(A.c([],t.P))
s.aq("API Response: "+this.a+" (status: 0)","Request timed out",null,null)
this.b.bi(new A.ec("Request timed out \u2014 please try again."))},
$S:4}
A.hV.prototype={
$0(){var s=0,r=A.t(t.b),q,p=2,o=[],n=[],m=this,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3
var $async$$0=A.u(function(a4,a5){if(a4===1){o.push(a5)
s=p}for(;;)switch(s){case 0:p=3
l=0,e=m.a,d=v.G,c=m.b,b=e.a+"/auth/refresh",a=t.a
case 6:if(!(l<2)){s=8
break}k=d.window.localStorage.getItem("refresh_token")
if(k!=null)e.c=k
a0=e.c
if(a0==null){s=8
break}j=a0
p=10
i=e.b
e.b=a0
s=13
return A.j(e.iN("POST",b),$async$$0)
case 13:h=a5
e.b=i
g=a.a(B.e.X(h,null))
e.fg(A.aJ(J.a2(g,"token")),A.aJ(J.a2(g,"refresh_token")))
a0=$.d7()
a1=a0.a
if(a1.a<=1)a1.aP("INFO","Access token refreshed",null,null,a0.b)
a0=c.a
if((a0.a&30)!==0)A.ao(A.az("Future already completed"))
a0.aB(!0)
n=[1]
s=4
break
p=3
s=12
break
case 10:p=9
a3=o.pop()
a0=d.window
f=a0.localStorage.getItem("refresh_token")
if(f!=null&&f!==j){s=7
break}s=8
break
s=12
break
case 9:s=3
break
case 12:case 7:++l
s=6
break
case 8:$.d7().dg("Token refresh failed")
e.eN()
c.aF(!1)
n.push(5)
s=4
break
case 3:n=[2]
case 4:p=2
m.a.e=null
s=n.pop()
break
case 5:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$$0,r)},
$S:15}
A.hh.prototype={
j(a){return"HTTP "+this.a+": "+this.b}}
A.h3.prototype={
kw(){var s
try{v.G.window.localStorage.removeItem("ui_logs")}catch(s){}},
j6(a){var s,r,q,p
try{s=v.G.window.localStorage
r=s.getItem("ui_logs")
q=r!=null?t.j.a(B.e.X(r,null)):[]
J.eR(q,a)
if(J.a9(q)>1000)J.pE(q,0,J.a9(q)-1000)
s.setItem("ui_logs",B.e.ar(q,null))}catch(p){}},
$iq2:1}
A.nM.prototype={
$4$hint$type(a,b,c,d){var s,r,q,p,o=v.G,n=o.document.createElement("label")
n.className="trellis-member-field"
s=o.document.createElement("span")
s.className="trellis-member-field-label"
s.textContent=a
n.appendChild(s)
r=o.document.createElement("input")
r.type=d
r.className="trellis-member-input"
r.setAttribute("data-field",b)
A:{if("email"===b){q="email"
break A}if("password"===b){q="new-password"
break A}q="name"
break A}r.autocomplete=q
n.appendChild(r)
if(c.length!==0){p=o.document.createElement("span")
p.className="trellis-member-field-hint"
p.textContent=c
n.appendChild(p)}this.a.appendChild(n)
return r},
$2(a,b){return this.$4$hint$type(a,b,"","text")},
$3$type(a,b,c){return this.$4$hint$type(a,b,"",c)},
$S:94}
A.nK.prototype={
$1(a){var s,r,q,p=this,o=p.a.querySelector(".trellis-member-row-value")
if(o!=null){s=a.h(0,"role")
A.au(o,J.A(s==null?"member":s))}s=a.h(0,"name")
A.rL(p.b,J.A(s==null?"":s))
s=a.h(0,"email")
A.rL(p.c,J.A(s==null?"":s))
s=p.d.ownerDocument
s=s==null?null:s.activeElement
r=p.e
if(!J.k(s,r)){s=a.h(0,"bio")
q=J.A(s==null?"":s)
if(!J.k(r.value,q))r.value=q}},
$S:2}
A.nL.prototype={
$1(a){return this.fH(a)},
fH(a1){var s=0,r=A.t(t.H),q,p=2,o=[],n=[],m=this,l,k,j,i,h,g,f,e,d,c,b,a,a0
var $async$$1=A.u(function(a2,a3){if(a2===1){o.push(a3)
s=p}for(;;)switch(s){case 0:a=m.a
a.disabled=!0
e=m.b
e.textContent=""
p=4
d=m.c
l=d.gaU()
if(l==null){d=A.az("no api client")
throw A.a(d)}k=A.i(t.N,t.z)
j=J.ov(m.d.value)
i=J.ov(m.e.value)
c=m.f
h=c.value
g=J.ov(m.r.value)
if(J.a9(j)!==0)J.d9(k,"name",j)
if(J.a9(i)!==0)J.d9(k,"email",i)
if(J.a9(h)!==0)J.d9(k,"password",h)
if(J.a9(g)!==0)J.d9(k,"bio",g)
if(k.a===0){e.textContent="Nothing to update."
n=[1]
s=5
break}s=7
return A.j(l.c3("/auth/profile",k),$async$$1)
case 7:c.value=""
e.textContent="Saved."
s=8
return A.j(d.c5("profile"),$async$$1)
case 8:n.push(6)
s=5
break
case 4:p=3
a0=o.pop()
f=A.Q(a0)
e.textContent="Save failed: "+A.d(f)
n.push(6)
s=5
break
case 3:n=[2]
case 5:p=2
a.disabled=!1
s=n.pop()
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$$1,r)},
$S:11}
A.k2.prototype={
S(){return"LoginRenderMode."+this.b}}
A.n6.prototype={
$1(a){a.preventDefault()
this.a.remove()},
$S:1}
A.n7.prototype={
$1(a){var s=this.a
if(J.k(a.target,s))s.remove()},
$S:1}
A.mv.prototype={
$1(a){var s=this.a
if(s.readOnly)s.readOnly=!1},
$S:4}
A.mH.prototype={
$1(a){a.preventDefault()
A.n9(this.a,this.b,"register")},
$S:1}
A.mI.prototype={
$1(a){a.preventDefault()
A.n9(this.a,this.b,"magic")},
$S:1}
A.mJ.prototype={
$1(a){var s=this
a.preventDefault()
A.wi(s.a.value,s.b.value,s.c,s.d,s.e)},
$S:1}
A.mK.prototype={
$1(a){a.preventDefault()
A.n9(this.a,this.b,"login")},
$S:1}
A.mL.prototype={
$1(a){var s=this
a.preventDefault()
A.wj(s.a.value,s.b,s.c,s.d,s.e)},
$S:1}
A.mM.prototype={
$1(a){a.preventDefault()
A.n9(this.a,this.b,"login")},
$S:1}
A.mN.prototype={
$1(a){var s=this
a.preventDefault()
A.wk(s.a.value,s.b.value,s.c.value,s.d.value,s.e,s.f,s.r)},
$S:1}
A.mQ.prototype={
$1(a){var s,r,q,p=null,o="refresh_token",n=t.a.a(B.e.X(a,p))
if(n.h(0,"token")!=null){s=v.G
r=s.window.localStorage
r.setItem("auth_token",A.aI(n.h(0,"token")))
if(n.h(0,o)!=null)r.setItem("refresh_token",A.aI(n.h(0,o)))
r.setItem("current_user",B.e.ar(n.h(0,"user"),p))
q=$.B;(q==null?$.B=new A.S(A.c([],t.P)):q).aX("User action: login_success",p,p,p)
if(!this.a)s.document.getElementById("login-modal").remove()
s.window.location.href=A.rg()}else{this.b.disabled=!1
s=this.c
q=A.aJ(n.h(0,"message"))
if(q==null)q="Login failed"
s.textContent=q
s.style.display="block"}},
$S:21}
A.mR.prototype={
$1(a){var s,r
this.a.disabled=!1
s=this.b
s.textContent=A.p8(a,"An error occurred. Please try again.")
s.style.display="block"
s=A.d(a)
r=$.B
if(r==null)r=$.B=new A.S(A.c([],t.P))
r.au("Login failed: "+s,null,null,null)},
$S:10}
A.mS.prototype={
$1(a){var s,r,q,p,o=null
this.a.disabled=!1
s=A.aJ(t.a.a(B.e.X(a,o)).h(0,"dev_url"))
r=s!=null&&s.length!==0
q=this.b
if(r){q.textContent="No mail transport configured \u2014 dev sign-in link: "
p=v.G.document.createElement("a")
p.href=s
p.textContent="Sign in"
q.appendChild(p)}else q.textContent="Check your email \u2014 the sign-in link works once and expires in 15 minutes."
q.style.display="block"
r=$.B;(r==null?$.B=new A.S(A.c([],t.P)):r).aX("User action: magic_link_sent",o,o,o)},
$S:21}
A.mT.prototype={
$1(a){var s,r
this.a.disabled=!1
s=this.b
s.textContent=A.p8(a,"An error occurred. Please try again.")
s.style.display="block"
s=A.d(a)
r=$.B
if(r==null)r=$.B=new A.S(A.c([],t.P))
r.au("Magic-link request failed: "+s,null,null,null)},
$S:10}
A.mU.prototype={
$1(a){var s,r,q,p=null,o="refresh_token",n=t.a.a(B.e.X(a,p))
if(n.h(0,"token")!=null){s=v.G
r=s.window.localStorage
r.setItem("auth_token",A.aI(n.h(0,"token")))
if(n.h(0,o)!=null)r.setItem("refresh_token",A.aI(n.h(0,o)))
r.setItem("current_user",B.e.ar(n.h(0,"user"),p))
q=$.B;(q==null?$.B=new A.S(A.c([],t.P)):q).aX("User action: register_success",p,p,p)
if(!this.a)s.document.getElementById("login-modal").remove()
s.window.location.href=A.rg()}else{s=this.b
q=A.aJ(n.h(0,"message"))
if(q==null)q="Registration failed"
s.textContent=q
s.style.display="block"
this.c.disabled=!1}},
$S:21}
A.mV.prototype={
$1(a){var s,r=this.a
r.textContent=A.p8(a,"An error occurred. Please try again.")
r.style.display="block"
this.b.disabled=!1
r=A.d(a)
s=$.B
if(s==null)s=$.B=new A.S(A.c([],t.P))
s.au("Registration failed: "+r,null,null,null)},
$S:10}
A.nQ.prototype={
$1(a){var s,r,q,p,o=t.g.a(a.h(0,"appointments"))
if(o==null)o=B.n
s=this.a
s.aA(o,new A.nN(),new A.nO(),new A.nP())
r=a.h(0,"intake")
if(t.f.b(r)){q=r.h(0,"status")
p=q==null?r.h(0,"intake_status"):q}else p=null
q=J.bM(p)
if(q.M(p,"submitted"))q="Intake submitted \u2014 awaiting review."
else q=q.M(p,"draft")?"Intake in progress.":""
this.b.textContent=q
s=s.c.a===0?"No appointments.":""
this.c.textContent=s},
$S:2}
A.nN.prototype={
$1(a){var s=a.h(0,"id")
return A.d(s==null?"":s)},
$S:3}
A.nO.prototype={
$1(a){var s,r,q=a.h(0,"starts_at")
q=A.d(q==null?"":q)
s=a.h(0,"status")
s=A.d(s==null?"":s)
r=a.h(0,"intake_status")
return q+"|"+s+"|"+A.d(r==null?"":r)},
$S:3}
A.nP.prototype={
$2(a,b){var s=a.querySelector(".trellis-member-row-value")
if(s!=null)A.au(s,A.r9(b))},
$S:9}
A.nT.prototype={
$2(a,b){var s,r,q=v.G,p=q.document.createElement("div")
p.className="trellis-member-chip"
s=q.document.createElement("span")
s.className="trellis-member-chip-value"
s.textContent="\u2026"
r=q.document.createElement("span")
r.className="trellis-member-chip-label"
r.textContent=b
p.appendChild(s)
p.appendChild(r)
this.a.appendChild(p)
p.appendChild(A.bL(a))
return s},
$S:98}
A.o_.prototype={
$2(a,b){var s=this.a.a
s===$&&A.K()
s.f.l(0,a,b)},
$S:99}
A.nU.prototype={
$1(a){var s=a.h(0,"name")
A.au(this.a,"Welcome back, "+A.d(s==null?"member":s)+".")},
$S:2}
A.nV.prototype={
$1(a){var s=a.h(0,"unread")
A.au(this.a,A.d(s==null?0:s))},
$S:2}
A.nW.prototype={
$1(a){var s=a.h(0,"total")
A.au(this.a,A.d(s==null?0:s))},
$S:2}
A.nX.prototype={
$1(a){var s,r=t.g.a(a.h(0,"appointments"))
if(r==null)r=B.n
s=J.tG(r,new A.nR())
A.au(this.a,""+new A.aU(s,new A.nS(),s.$ti.i("aU<f.E>")).gk(0))},
$S:2}
A.nR.prototype={
$1(a){var s
if(t.f.b(a)){s=a.h(0,"starts_at")
s=J.tu(s==null?"":s,"")}else s=!1
return s},
$S:24}
A.nS.prototype={
$1(a){var s=A.aJ(t.f.a(a).h(0,"starts_at"))
return A.wq(s==null?"":s)},
$S:24}
A.nY.prototype={
$1(a){var s=t.g.a(a.h(0,"orders"))
A.au(this.a,""+J.a9(s==null?B.n:s))},
$S:2}
A.nZ.prototype={
$1(a){var s=t.gw.a(a.h(0,"member")),r=A.aJ(s==null?null:s.h(0,"role")),q=a.h(0,"role_rank"),p=A.hF(q==null?0:q)
if(r==null)q=p>0?"member":"stranger"
else q=r
A.au(this.a,q)},
$S:2}
A.o3.prototype={
$1(a){var s,r=t.g.a(a.h(0,"conversations"))
if(r==null)r=B.n
s=this.a
s.aA(r,new A.o0(),new A.o1(),new A.o2())
this.b.hidden=s.c.a>0},
$S:2}
A.o0.prototype={
$1(a){var s=a.h(0,"id")
return A.d(s==null?"":s)},
$S:3}
A.o1.prototype={
$1(a){var s,r=a.h(0,"last_message_at")
r=A.d(r==null?"":r)
s=a.h(0,"unread_count")
return r+"|"+A.d(s==null?0:s)},
$S:3}
A.o2.prototype={
$2(a,b){var s,r,q=a.querySelector(".trellis-member-row-value")
if(q!=null)A.au(q,A.ra(b))
s=a.classList
r=b.h(0,"unread_count")
s.toggle("is-unread",A.hF(r==null?0:r)>0)},
$S:9}
A.o7.prototype={
$1(a){var s,r,q=t.g.a(a.h(0,"data"))
if(q==null)q=B.n
s=this.a
s.aA(q,new A.o4(),new A.o5(),new A.o6())
s=s.c
this.b.hidden=s.a>0
if(s.a!==0){s=a.h(0,"unread")
r=J.k(s==null?0:s,0)}else r=!0
this.c.hidden=r},
$S:2}
A.o4.prototype={
$1(a){var s=a.h(0,"id")
return A.d(s==null?"":s)},
$S:3}
A.o5.prototype={
$1(a){var s,r=a.h(0,"read_at")
r=A.d(r==null?"":r)
s=a.h(0,"title")
if(s==null)s=a.h(0,"body")
return r+"|"+A.d(s==null?"":s)},
$S:3}
A.o6.prototype={
$2(a,b){var s=a.querySelector(".trellis-member-row-value")
if(s!=null)A.au(s,A.rc(b))
a.classList.toggle("is-unread",b.h(0,"read_at")==null)},
$S:9}
A.o8.prototype={
$1(a){return this.fI(a)},
fI(a){var s=0,r=A.t(t.H),q,p=2,o=[],n=this,m,l,k,j
var $async$$1=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:p=4
l=n.a
m=l.gaU()
if(m==null){s=1
break}s=7
return A.j(m.bo("/notifications/read-all",B.z),$async$$1)
case 7:s=8
return A.j(l.c5("notifications"),$async$$1)
case 8:p=2
s=6
break
case 4:p=3
j=o.pop()
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$$1,r)},
$S:11}
A.mA.prototype={
$1(a){return this.fF(a)},
fF(a){var s=0,r=A.t(t.H),q,p=2,o=[],n=this,m,l,k
var $async$$1=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:p=4
m=n.a
if(m==null){s=1
break}s=7
return A.j(m.bo("/notifications/"+n.b+"/read",B.z),$async$$1)
case 7:s=8
return A.j($.aC().c5("notifications"),$async$$1)
case 8:p=2
s=6
break
case 4:p=3
k=o.pop()
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$$1,r)},
$S:11}
A.oc.prototype={
$1(a){var s,r=t.g.a(a.h(0,"orders"))
if(r==null)r=B.n
s=this.a
s.aA(r,new A.o9(),new A.oa(),new A.ob())
s=s.c.a===0?"No orders.":""
this.b.textContent=s},
$S:2}
A.o9.prototype={
$1(a){var s=a.h(0,"id")
return A.d(s==null?"":s)},
$S:3}
A.oa.prototype={
$1(a){var s,r,q=a.h(0,"status")
q=A.d(q==null?"":q)
s=a.h(0,"total_cents")
if(s==null)s=a.h(0,"total")
s=A.d(s==null?"":s)
r=a.h(0,"created_at")
if(r==null)r=a.h(0,"created")
return q+"|"+s+"|"+A.d(r==null?"":r)},
$S:3}
A.ob.prototype={
$2(a,b){var s=a.querySelector(".trellis-member-row-value")
if(s!=null)A.au(s,A.r8(b))},
$S:9}
A.bc.prototype={
aA(a,b,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=t.N,c=A.dz(d)
for(s=J.ah(a),r=e.d,q=e.c,p=t.z,o=t.f,n=e.b,m=e.a,l=null;s.m();){k=s.gn()
if(!o.b(k))continue
j=k.Y(0,d,p)
i=b.$1(j)
if(i.length===0||!c.v(0,i))continue
h=a0.$1(j)
g=q.h(0,i)
if(g==null){g=m.$1(j)
q.l(0,i,g)
r.l(0,i,h)
if(l==null){f=n.firstChild
if(f!=null)n.insertBefore(g,f)
else n.appendChild(g)}else if(l.nextSibling==null)n.appendChild(g)
else n.insertBefore(g,l.nextSibling)}else if(r.h(0,i)!==h){r.l(0,i,h)
a1.$2(g,j)}l=g}q.a6(0,new A.k8(e,c))},
gk(a){return this.c.a}}
A.k8.prototype={
$2(a,b){if(this.b.t(0,a))return!1
b.remove()
this.a.d.C(0,a)
return!0},
$S:101}
A.og.prototype={
$1(a){var s,r=t.g.a(a.h(0,"sessions"))
if(r==null)r=B.n
s=this.a
s.aA(r,new A.od(),new A.oe(),new A.of())
s=s.c.a===0?"No active sessions.":""
this.b.textContent=s},
$S:2}
A.od.prototype={
$1(a){var s=a.h(0,"id")
return A.d(s==null?"":s)},
$S:3}
A.oe.prototype={
$1(a){var s,r=a.h(0,"last_used_at")
r=A.d(r==null?"":r)
s=a.h(0,"current")
return r+"|"+A.d(s==null?!1:s)},
$S:3}
A.of.prototype={
$2(a,b){var s=a.querySelector(".trellis-member-row-value")
if(s!=null)A.au(s,A.rb(b))
a.classList.toggle("is-current",J.k(b.h(0,"current"),!0))},
$S:9}
A.mz.prototype={
$1(a){return this.fE(a)},
fE(a){var s=0,r=A.t(t.H),q,p=2,o=[],n=this,m,l,k,j,i
var $async$$1=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:j=n.a
j.disabled=!0
p=4
l=$.aC()
m=l.gaU()
if(m==null){s=1
break}s=7
return A.j(m.bT("/domicile/sessions/"+n.b),$async$$1)
case 7:s=8
return A.j(l.c5("sessions"),$async$$1)
case 8:p=2
s=6
break
case 4:p=3
i=o.pop()
j.disabled=!1
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$$1,r)},
$S:11}
A.on.prototype={
$1(a){var s,r,q,p,o,n=t.g,m=n.a(a.h(0,"provisioned"))
if(m==null)m=B.n
s=this.a
s.aA(m,new A.oh(),new A.oi(),new A.oj())
r=n.a(a.h(0,"requests"))
if(r==null)r=B.n
n=this.b
n.aA(r,new A.ok(),new A.ol(),new A.om())
q=a.h(0,"control")
p=J.A(q==null?"":q)
o=A.c([],t.s)
if(s.c.a===0&&n.c.a===0)o.push("No sites yet.")
if(p==="not_linked")o.push("Control account not linked.")
this.c.textContent=B.c.ag(o," ")},
$S:2}
A.oh.prototype={
$1(a){var s=a.h(0,"domain")
return A.d(s==null?"":s)},
$S:3}
A.oi.prototype={
$1(a){var s=a.h(0,"domain")
return A.d(s==null?"":s)},
$S:3}
A.oj.prototype={
$2(a,b){var s,r,q=a.querySelector(".trellis-member-row-value")
if(q!=null){s=b.h(0,"domain")
A.au(q,"Live \u2014 "+A.d(s==null?"":s))}r=a.querySelector("a.trellis-member-row-link")
if(r!=null){s=b.h(0,"domain")
r.href="https://"+A.d(s==null?"":s)}},
$S:9}
A.ok.prototype={
$1(a){var s=a.h(0,"id")
if(s==null)s=a.h(0,"domain")
return A.d(s==null?"":s)},
$S:3}
A.ol.prototype={
$1(a){var s,r=a.h(0,"status")
r=A.d(r==null?"":r)
s=a.h(0,"domain")
return r+"|"+A.d(s==null?"":s)},
$S:3}
A.om.prototype={
$2(a,b){var s=a.querySelector(".trellis-member-row-value")
if(s!=null)A.au(s,A.ri(b))},
$S:9}
A.oo.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i=this.a,h=i.a
if(h!=null)h.remove()
i.a=null
h=a.h(0,"village")
s=J.A(h==null?"":h)
r=a.h(0,"member")
q=a.h(0,"role_rank")
p=a.h(0,"petition")
h=v.G
o=h.document.createElement("div")
o.className="trellis-member-village-detail"
i.a=o
i=t.f
if(i.b(r)){i=r.h(0,"role")
n=J.A(i==null?"member":i)
i=r.h(0,"name")
if(i==null)i=r.h(0,"email")
m=J.A(i==null?"":i)
l=h.document.createElement("p")
l.className="trellis-member-empty"
if(m.length===0)i="Role: "+n
else{i=typeof q=="number"?" (rank "+A.d(q)+")":""
i=m+" \u2014 "+n+i}l.textContent=i
o.appendChild(l)}else if(i.b(p)){i=p.h(0,"status")
k=J.A(i==null?"pending":i)
l=h.document.createElement("p")
l.className="trellis-member-empty"
l.textContent="Join petition "+k+" \u2014 awaiting village approval."
o.appendChild(l)}else{l=h.document.createElement("p")
l.className="trellis-member-empty"
l.textContent="Not a member of this village yet."
o.appendChild(l)}if(s.length!==0){j=h.document.createElement("a")
j.className="trellis-member-row-link"
j.href="/village"
j.textContent="Open the village \u2192"
o.appendChild(j)}i=this.c
this.b.insertBefore(o,i)
i.textContent=""},
$S:2}
A.b2.prototype={}
A.e2.prototype={
dd(){return A.ai(["v",this.a,"html",this.b,"source",this.c],t.N,t.z)}}
A.kR.prototype={
d_(a){return this.k6(a)},
k6(a){var s=0,r=A.t(t.dJ),q,p=this,o
var $async$d_=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:o=A.uW(a)
if(o!=null){p.ir(a,o)
q=new A.b2(o.b)
s=1
break}q=p.bC(a)
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$d_,r)},
bC(a){return this.hS(a)},
hS(a){var s=0,r=A.t(t.dJ),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f
var $async$bC=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:p=4
j=n.a
j===$&&A.K()
s=7
return A.j(j.aj("/templates/"+a),$async$bC)
case 7:m=c
l=J.a2(m,"html")
if(typeof l=="string"&&l.length!==0){j=J.a2(m,"source")
i=j==null?null:J.A(j)
k=i==null?"server":i
j=J.a2(m,"v")
j=j==null?null:J.A(j)
if(j==null)j=""
A.oQ(a,j,l,k)
q=new A.b2(l)
s=1
break}p=2
s=6
break
case 4:p=3
f=o.pop()
s=6
break
case 3:s=2
break
case 6:g=B.bu.h(0,a)
if(g==null)g=$.uX.h(0,a)
if(g!=null){A.oQ(a,"",g,"bundled")
q=new A.b2(g)
s=1
break}q=B.bU
s=1
break
case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bC,r)},
ir(a,b){var s=$.qi.h(0,a)
if(s!=null&&new A.O(Date.now(),0,!1).aH(s).a<3e7)return
$.qi.l(0,a,new A.O(Date.now(),0,!1))
new A.kS(this,a,b).$0()}}
A.kS.prototype={
$0(){var s=0,r=A.t(t.b),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f
var $async$$0=A.u(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:p=4
j=n.a.a
j===$&&A.K()
i=n.b
s=7
return A.j(j.aj("/templates/"+i),$async$$0)
case 7:m=b
l=J.a2(m,"html")
if(typeof l!="string"||l.length===0){s=1
break}j=J.a2(m,"v")
h=j==null?null:J.A(j)
k=h==null?"":h
j=n.c
if(J.k(k,j.a)&&j.c!=="bundled"){s=1
break}j=J.a2(m,"source")
j=j==null?null:J.A(j)
if(j==null)j="server"
A.oQ(i,k,l,j)
$.pm().v(0,i)
p=2
s=6
break
case 4:p=3
f=o.pop()
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$$0,r)},
$S:15}
A.oz.prototype={}
A.eb.prototype={$ibB:1}
A.lA.prototype={
$1(a){return this.a.$1(a)},
$S:1}
A.nB.prototype={
$0(){return A.xx()},
$S:0}
A.nA.prototype={
$0(){},
$S:0};(function aliases(){var s=A.dP.prototype
s.h0=s.aZ
s=A.f6.prototype
s.ds=s.D
s=A.bu.prototype
s.fZ=s.O
s=J.bw.prototype
s.h_=s.j
s=A.cd.prototype
s.h1=s.b6
s=A.y.prototype
s.dt=s.U
s=A.df.prototype
s.fY=s.kc
s=A.es.prototype
s.h2=s.D})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_1,q=hunkHelpers._instance_0u,p=hunkHelpers._instance_1u,o=hunkHelpers._instance_2u,n=hunkHelpers._static_0
s(A,"wd","x7",102)
r(A,"wc","wE",13)
q(A.eS.prototype,"gcK","ja",0)
q(A.f_.prototype,"gfa","ku",0)
p(A.fx.prototype,"giv","iw",28)
var m
q(m=A.fg.prototype,"gbU","O",0)
p(m,"gkl","km",100)
p(m,"gek","j_",40)
p(m,"gjg","jh",12)
p(m,"gjb","jc",12)
p(m,"gji","jj",12)
p(A.h8.prototype,"giB","iC",7)
p(A.fA.prototype,"ghf","hg",31)
p(A.cj.prototype,"ghd","he",47)
p(A.h0.prototype,"gi7","i8",7)
p(A.fM.prototype,"gjU","jV",7)
o(m=A.f0.prototype,"gkx","ky",48)
q(m,"ghI","hJ",0)
q(m,"giz","iA",0)
p(m=A.dP.prototype,"giD","iE",7)
p(m,"giF","iG",7)
p(m=A.fo.prototype,"ghi","hj",7)
p(m,"ge1","i4",1)
p(A.fk.prototype,"giH","iI",1)
p(A.f8.prototype,"git","iu",1)
p(A.fi.prototype,"gjT","eW",14)
q(m=A.bu.prototype,"gbU","O",0)
p(m,"gi1","i2",57)
q(A.cw.prototype,"gbU","O",0)
p(A.aE.prototype,"geQ","A",58)
r(A,"x1","v4",22)
r(A,"x2","v5",22)
r(A,"x3","v6",22)
n(A,"rr","wQ",0)
s(A,"x5","wG",17)
n(A,"x4","wF",0)
o(A.C.prototype,"ghu","hv",17)
q(A.cT.prototype,"gix","iy",0)
r(A,"xb","wa",33)
q(A.ef.prototype,"gjy","D",0)
r(A,"xc","v2",38)
p(A.fa.prototype,"ghQ","bB",91)
q(A.bt.prototype,"giL","cH",0)
s(A,"x_","xR",5)
s(A,"xA","xT",5)
r(A,"xz","vW",8)
s(A,"xB","xU",5)
s(A,"xD","xV",5)
r(A,"xC","vX",8)
s(A,"xF","xW",5)
r(A,"xE","vY",8)
s(A,"xH","xX",5)
r(A,"xG","vZ",8)
s(A,"xJ","xY",5)
r(A,"xI","w_",8)
s(A,"xM","xZ",5)
r(A,"xL","wO",8)
r(A,"xK","wJ",8)
s(A,"xN","y_",5)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.m,null)
q(A.m,[A.eS,A.i_,A.bU,A.i6,A.kH,A.cc,A.dW,A.c_,A.iD,A.dP,A.kO,A.dd,A.f3,A.f7,A.ks,A.cQ,A.fS,A.dV,A.lz,A.jo,A.iW,A.fn,A.jx,A.jw,A.jv,A.f9,A.dh,A.cf,A.f,A.cx,A.c0,A.dp,A.H,A.da,A.fx,A.aZ,A.jP,A.f4,A.kl,A.dM,A.kf,A.i5,A.fA,A.cj,A.h0,A.fM,A.fc,A.ky,A.kn,A.f0,A.kp,A.fz,A.ln,A.ms,A.b3,A.cS,A.cV,A.lL,A.ko,A.oN,A.kt,A.hT,A.dj,A.jd,A.je,A.kD,A.kC,A.ha,A.k9,A.km,A.jC,A.jD,A.iG,A.kV,A.fo,A.eV,A.f6,A.f8,A.iZ,A.iK,A.fl,A.fi,A.ju,A.le,A.bu,A.h2,A.oC,J.G,A.dQ,J.cr,A.eY,A.F,A.y,A.kF,A.b1,A.cD,A.h4,A.fU,A.fd,A.h5,A.dl,A.fY,A.cW,A.cu,A.bH,A.bh,A.kY,A.kh,A.dk,A.ep,A.k_,A.cA,A.cB,A.fy,A.fu,A.eh,A.lg,A.dS,A.md,A.lv,A.hz,A.aR,A.he,A.ev,A.mf,A.dC,A.eu,A.e_,A.hx,A.ad,A.cM,A.bo,A.cd,A.e5,A.bG,A.C,A.h7,A.hb,A.lx,A.hm,A.cT,A.hu,A.mu,A.hg,A.lV,A.cU,A.hl,A.hy,A.dE,A.hk,A.fV,A.f1,A.df,A.ll,A.is,A.eZ,A.hr,A.lT,A.lw,A.me,A.hA,A.eE,A.O,A.aD,A.fK,A.dR,A.ec,A.b_,A.R,A.E,A.hw,A.a_,A.eC,A.l4,A.hs,A.bz,A.kg,A.lO,A.fe,A.ht,A.ce,A.iB,A.fI,A.aq,A.cC,A.cP,A.cb,A.cI,A.i8,A.ir,A.kU,A.j1,A.S,A.kA,A.ia,A.ie,A.iS,A.fa,A.kG,A.cL,A.k1,A.dD,A.bF,A.ck,A.eq,A.m7,A.l3,A.bt,A.hh,A.h3,A.bc,A.b2,A.e2,A.kR,A.oz,A.eb])
q(A.bU,[A.iE,A.i4,A.i0,A.i1,A.i2,A.mE,A.kK,A.iu,A.iv,A.ix,A.iX,A.j_,A.nI,A.j0,A.ly,A.iY,A.iF,A.na,A.nj,A.nk,A.nl,A.ni,A.jn,A.jp,A.jm,A.iL,A.mZ,A.n_,A.n0,A.n1,A.n2,A.n3,A.n4,A.n5,A.jL,A.jM,A.jN,A.jO,A.jV,A.jZ,A.jc,A.j8,A.jb,A.j9,A.lq,A.lp,A.lr,A.k6,A.la,A.lb,A.lc,A.ld,A.kz,A.lo,A.mt,A.lY,A.m0,A.m1,A.m2,A.m3,A.m4,A.m5,A.kw,A.jf,A.iV,A.kb,A.kW,A.iI,A.lu,A.iz,A.kQ,A.jF,A.nr,A.nt,A.mg,A.li,A.lh,A.mx,A.mh,A.mi,A.js,A.lJ,A.kM,A.mc,A.mb,A.lN,A.k3,A.lR,A.iP,A.iQ,A.ny,A.nG,A.nH,A.jJ,A.ne,A.j2,A.j3,A.j4,A.j5,A.il,A.im,A.ij,A.iq,A.iT,A.mX,A.hW,A.hX,A.hY,A.nM,A.nK,A.nL,A.n6,A.n7,A.mv,A.mH,A.mI,A.mJ,A.mK,A.mL,A.mM,A.mN,A.mQ,A.mR,A.mS,A.mT,A.mU,A.mV,A.nQ,A.nN,A.nO,A.nU,A.nV,A.nW,A.nX,A.nR,A.nS,A.nY,A.nZ,A.o3,A.o0,A.o1,A.o7,A.o4,A.o5,A.o8,A.mA,A.oc,A.o9,A.oa,A.og,A.od,A.oe,A.mz,A.on,A.oh,A.oi,A.ok,A.ol,A.oo,A.lA])
q(A.iE,[A.i3,A.kI,A.kJ,A.iw,A.ke,A.kk,A.nw,A.jq,A.mD,A.jW,A.jX,A.jY,A.jR,A.jS,A.jT,A.k7,A.lZ,A.m_,A.lM,A.ku,A.kv,A.ji,A.jh,A.jg,A.kc,A.mW,A.lf,A.nE,A.lj,A.lk,A.mk,A.mj,A.jr,A.lB,A.lF,A.lE,A.lD,A.lC,A.lI,A.lH,A.lG,A.kN,A.ls,A.lW,A.ma,A.n8,A.mp,A.mo,A.iC,A.nf,A.ib,A.ih,A.ig,A.hZ,A.hV,A.kS,A.nB,A.nA])
r(A.it,A.dP)
r(A.f_,A.kO)
q(A.f_,[A.cs,A.ct])
q(A.dd,[A.c8,A.ca])
q(A.ks,[A.kd,A.kj])
q(A.cQ,[A.c7,A.c9])
q(A.dV,[A.fH,A.fJ])
q(A.lz,[A.bQ,A.bX,A.eU,A.ds,A.dx,A.jK,A.b7,A.h1,A.dY,A.bf,A.by,A.dN,A.eW,A.dc,A.be,A.kB,A.k2])
r(A.ff,A.iW)
q(A.iF,[A.ng,A.nv,A.iN,A.iM,A.jU,A.jQ,A.ja,A.iJ,A.iA,A.ns,A.my,A.nc,A.jt,A.lK,A.m9,A.k0,A.k4,A.lU,A.l6,A.l5,A.nC,A.j6,A.io,A.ip,A.ii,A.ik,A.nP,A.nT,A.o_,A.o2,A.o6,A.ob,A.k8,A.of,A.oj,A.om])
q(A.f,[A.e9,A.bE,A.l,A.bb,A.aU,A.bj,A.dZ,A.ci,A.h6,A.hv,A.cY])
q(A.H,[A.ap,A.bv,A.bm,A.fv,A.fX,A.fT,A.hd,A.dw,A.eT,A.aP,A.dX,A.fW,A.bk,A.f5])
q(A.ap,[A.fj,A.dm,A.dn])
r(A.fg,A.kl)
r(A.h8,A.i5)
r(A.hC,A.ln)
r(A.lX,A.hC)
q(A.kC,[A.iU,A.ka])
r(A.iR,A.ha)
q(A.iR,[A.kE,A.fm,A.kx])
q(A.fm,[A.jy,A.hU,A.jj])
q(A.f6,[A.iH,A.fk])
q(A.bu,[A.hc,A.cw])
q(J.G,[J.ft,J.dt,J.dv,J.c3,J.c4,J.cz,J.c2])
q(J.dv,[J.bw,J.o,A.cF,A.dI])
q(J.bw,[J.fL,J.bC,J.af])
r(J.fs,A.dQ)
r(J.jE,J.o)
q(J.cz,[J.cy,J.du])
q(A.bE,[A.bR,A.eG])
r(A.ea,A.bR)
r(A.e3,A.eG)
r(A.bS,A.e3)
q(A.F,[A.bT,A.aE,A.ed,A.hi])
r(A.cO,A.y)
r(A.bV,A.cO)
q(A.l,[A.a4,A.bZ,A.U,A.ba,A.dy,A.ch,A.eg])
q(A.a4,[A.dT,A.aj,A.dA,A.hj])
r(A.bY,A.bb)
r(A.cv,A.bj)
q(A.cW,[A.hn,A.ho,A.hp])
q(A.hn,[A.aG,A.hq,A.bq])
r(A.em,A.ho)
r(A.en,A.hp)
q(A.cu,[A.ae,A.dq])
q(A.bh,[A.de,A.eo])
q(A.de,[A.bW,A.dr])
r(A.dL,A.bm)
q(A.kQ,[A.kL,A.db])
r(A.c5,A.aE)
r(A.cE,A.cF)
q(A.dI,[A.dG,A.cG])
q(A.cG,[A.ei,A.ek])
r(A.ej,A.ei)
r(A.dH,A.ej)
r(A.el,A.ek)
r(A.ay,A.el)
q(A.dH,[A.fB,A.fC])
q(A.ay,[A.fD,A.fE,A.fF,A.dJ,A.fG,A.dK,A.bd])
r(A.ew,A.hd)
r(A.er,A.cM)
r(A.e6,A.er)
r(A.P,A.e6)
r(A.e7,A.bo)
r(A.cR,A.e7)
q(A.cd,[A.et,A.e0])
r(A.aA,A.e5)
r(A.e8,A.hb)
r(A.m8,A.mu)
r(A.ee,A.ed)
r(A.bp,A.eo)
r(A.eB,A.dE)
r(A.bD,A.eB)
r(A.es,A.fV)
r(A.ef,A.es)
q(A.f1,[A.ic,A.j7,A.jG])
q(A.df,[A.id,A.hf,A.jI,A.jH,A.l9,A.l8])
q(A.is,[A.lm,A.lt,A.hB])
r(A.mn,A.lm)
r(A.fw,A.dw)
r(A.lQ,A.eZ)
r(A.lS,A.lT)
r(A.l7,A.j7)
r(A.hD,A.hA)
r(A.mq,A.hD)
q(A.aP,[A.cK,A.fp])
r(A.h9,A.eC)
q(A.fI,[A.cH,A.bi])
q(A.ck,[A.bI,A.eF,A.cX])
s(A.ha,A.iG)
s(A.hC,A.ms)
s(A.cO,A.fY)
s(A.eG,A.y)
s(A.ei,A.y)
s(A.ej,A.dl)
s(A.ek,A.y)
s(A.el,A.dl)
s(A.eB,A.hy)
s(A.hD,A.fV)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{e:"int",L:"double",rD:"num",b:"String",D:"bool",E:"Null",v:"List",m:"Object",z:"Map",h:"JSObject"},mangledNames:{},types:["~()","~(h)","~(z<b,@>)","b(z<b,@>)","E(h)","h(cL,pP?)","D(aZ)","~(e)","h(z<b,@>)","~(h,z<b,@>)","E(@)","I<~>(h)","~(D)","~(eX?)","h?(e)","I<E>()","h(m?)","~(m,aS)","I<~>()","E()","~(@)","E(b)","~(~())","~(b,@)","D(@)","v<h>()","h([h?])","E(m,aS)","D(aq)","I<h>([h?])","~(v<h>,h)","~(b)","aq()","@(@)","@(b)","~(m?,m?)","@()","e(b?)","b(b)","cV()","~(b7)","E(m?)","h()","e(h)","cc?(b8,b,b)","c7()","cj()","~(af)","~(h,v<cb>)","~({allowPlatformDefault:D})","cS()","I<bz>(b,z<b,b>)","E(af,af)","D(oP)","~(L)","ue?()","I<+(b,ap?)>()","~(bi?)","D(m?)","ct(ca)","@(@,b)","E(~)","R<e,b>(R<b,b>)","c9()","E(~())","~(m?)","b(m?)","E(@,aS)","~(e,@)","I<h>()","~(@,@)","cs(c8)","e()","~(e,D(aZ))","z<b,b>(z<b,b>,b)","0&(b,e?)","m?(m?)","cx(@)","b(e)","I<~>([h?])","E(@,@)","D(b)","D(e,e)","~(b,b)","E(o<m?>,h)","D(b,v<h>)","D(h)","D(h,b)","b8(m?)","E(b2)","~(kX)","I<z<b,@>>(bA<b>)","D(e)","I<b>()","h(b,b{hint:b,type:b})","b?(b)","~(v<m?>)","~(bd)","h(b,b)","~(b,~(z<b,@>))","~(cP)","D(b,h)","b(b,b)","c0(@)","ce()","O()"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"2;":(a,b)=>c=>c instanceof A.aG&&a.b(c.a)&&b.b(c.b),"2;at,met":(a,b)=>c=>c instanceof A.hq&&a.b(c.a)&&b.b(c.b),"2;nodes,stop":(a,b)=>c=>c instanceof A.bq&&a.b(c.a)&&b.b(c.b),"3;data,event,timeStamp":(a,b,c)=>d=>d instanceof A.em&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"4;queue,started,target,timer":a=>b=>b instanceof A.en&&A.xO(a,b.a)}}
A.vu(v.typeUniverse,JSON.parse('{"af":"bw","fL":"bw","bC":"bw","yn":"cF","cs":{"oJ":[]},"ct":{"oK":[]},"c8":{"dd":["h"]},"ca":{"dd":["h"]},"tS":{"tT":[]},"c7":{"cQ":[]},"c9":{"cQ":[]},"ap":{"H":[]},"fH":{"dV":["oJ","c8"]},"fJ":{"dV":["oK","ca"]},"fn":{"pV":[]},"e9":{"f":["1"],"f.E":"1"},"fj":{"ap":[],"H":[]},"dm":{"ap":[],"H":[]},"dn":{"ap":[],"H":[]},"hc":{"bu":[]},"cw":{"bu":[]},"o":{"v":["1"],"l":["1"],"G":[],"h":[],"f":["1"]},"ft":{"G":[],"D":[],"J":[]},"dt":{"G":[],"E":[],"J":[]},"dv":{"G":[],"h":[]},"bw":{"G":[],"h":[]},"c3":{"G":[]},"c4":{"G":[]},"fs":{"dQ":[]},"jE":{"o":["1"],"v":["1"],"l":["1"],"G":[],"h":[],"f":["1"]},"cz":{"L":[],"G":[]},"cy":{"L":[],"e":[],"G":[],"J":[]},"du":{"L":[],"G":[],"J":[]},"c2":{"b":[],"G":[],"J":[]},"bE":{"f":["2"]},"bR":{"bE":["1","2"],"f":["2"],"f.E":"2"},"ea":{"bR":["1","2"],"bE":["1","2"],"l":["2"],"f":["2"],"f.E":"2"},"e3":{"y":["2"],"v":["2"],"bE":["1","2"],"l":["2"],"f":["2"]},"bS":{"e3":["1","2"],"y":["2"],"v":["2"],"bE":["1","2"],"l":["2"],"f":["2"],"y.E":"2","f.E":"2"},"bT":{"F":["3","4"],"z":["3","4"],"F.V":"4","F.K":"3"},"bv":{"H":[]},"bV":{"y":["e"],"v":["e"],"l":["e"],"f":["e"],"y.E":"e"},"l":{"f":["1"]},"a4":{"l":["1"],"f":["1"]},"dT":{"a4":["1"],"l":["1"],"f":["1"],"f.E":"1","a4.E":"1"},"bb":{"f":["2"],"f.E":"2"},"bY":{"bb":["1","2"],"l":["2"],"f":["2"],"f.E":"2"},"aj":{"a4":["2"],"l":["2"],"f":["2"],"f.E":"2","a4.E":"2"},"aU":{"f":["1"],"f.E":"1"},"bj":{"f":["1"],"f.E":"1"},"cv":{"bj":["1"],"l":["1"],"f":["1"],"f.E":"1"},"bZ":{"l":["1"],"f":["1"],"f.E":"1"},"dZ":{"f":["1"],"f.E":"1"},"cO":{"y":["1"],"v":["1"],"l":["1"],"f":["1"]},"cu":{"z":["1","2"]},"ae":{"cu":["1","2"],"z":["1","2"]},"ci":{"f":["1"],"f.E":"1"},"dq":{"cu":["1","2"],"z":["1","2"]},"de":{"bh":["1"],"bA":["1"],"l":["1"],"f":["1"]},"bW":{"bh":["1"],"bA":["1"],"l":["1"],"f":["1"]},"dr":{"bh":["1"],"bA":["1"],"l":["1"],"f":["1"]},"dL":{"bm":[],"H":[]},"fv":{"H":[]},"fX":{"H":[]},"ep":{"aS":[]},"fT":{"H":[]},"aE":{"F":["1","2"],"z":["1","2"],"F.V":"2","F.K":"1"},"U":{"l":["1"],"f":["1"],"f.E":"1"},"ba":{"l":["1"],"f":["1"],"f.E":"1"},"dy":{"l":["R<1,2>"],"f":["R<1,2>"],"f.E":"R<1,2>"},"c5":{"aE":["1","2"],"F":["1","2"],"z":["1","2"],"F.V":"2","F.K":"1"},"eh":{"fQ":[],"dF":[]},"h6":{"f":["fQ"],"f.E":"fQ"},"dS":{"dF":[]},"hv":{"f":["dF"],"f.E":"dF"},"bd":{"ay":[],"l2":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"G":[],"h":[],"f":["e"],"J":[],"y.E":"e"},"cF":{"G":[],"h":[],"b8":[],"J":[]},"cE":{"G":[],"h":[],"b8":[],"J":[]},"dI":{"G":[],"h":[]},"hz":{"b8":[]},"dG":{"eX":[],"G":[],"h":[],"J":[]},"cG":{"ax":["1"],"G":[],"h":[]},"dH":{"y":["L"],"v":["L"],"ax":["L"],"l":["L"],"G":[],"h":[],"f":["L"]},"ay":{"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"G":[],"h":[],"f":["e"]},"fB":{"jk":[],"y":["L"],"v":["L"],"ax":["L"],"l":["L"],"G":[],"h":[],"f":["L"],"J":[],"y.E":"L"},"fC":{"jl":[],"y":["L"],"v":["L"],"ax":["L"],"l":["L"],"G":[],"h":[],"f":["L"],"J":[],"y.E":"L"},"fD":{"ay":[],"jz":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"G":[],"h":[],"f":["e"],"J":[],"y.E":"e"},"fE":{"ay":[],"jA":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"G":[],"h":[],"f":["e"],"J":[],"y.E":"e"},"fF":{"ay":[],"jB":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"G":[],"h":[],"f":["e"],"J":[],"y.E":"e"},"dJ":{"ay":[],"l_":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"G":[],"h":[],"f":["e"],"J":[],"y.E":"e"},"fG":{"ay":[],"l0":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"G":[],"h":[],"f":["e"],"J":[],"y.E":"e"},"dK":{"ay":[],"l1":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"G":[],"h":[],"f":["e"],"J":[],"y.E":"e"},"ev":{"qn":[]},"hd":{"H":[]},"ew":{"bm":[],"H":[]},"bo":{"bB":["1"]},"eu":{"kX":[]},"e_":{"f2":["1"]},"cY":{"f":["1"],"f.E":"1"},"ad":{"H":[]},"P":{"cM":["1"]},"cR":{"bo":["1"],"bB":["1"]},"et":{"cd":["1"]},"e0":{"cd":["1"]},"e5":{"f2":["1"]},"aA":{"e5":["1"],"f2":["1"]},"C":{"I":["1"]},"e6":{"cM":["1"]},"e7":{"bo":["1"],"bB":["1"]},"er":{"cM":["1"]},"cT":{"bB":["1"]},"ed":{"F":["1","2"],"z":["1","2"]},"ee":{"ed":["1","2"],"F":["1","2"],"z":["1","2"],"F.V":"2","F.K":"1"},"ch":{"l":["1"],"f":["1"],"f.E":"1"},"bp":{"bh":["1"],"bA":["1"],"l":["1"],"f":["1"]},"y":{"v":["1"],"l":["1"],"f":["1"]},"F":{"z":["1","2"]},"eg":{"l":["2"],"f":["2"],"f.E":"2"},"dE":{"z":["1","2"]},"bD":{"z":["1","2"]},"dA":{"a4":["1"],"l":["1"],"f":["1"],"f.E":"1","a4.E":"1"},"bh":{"bA":["1"],"l":["1"],"f":["1"]},"eo":{"bh":["1"],"bA":["1"],"l":["1"],"f":["1"]},"hi":{"F":["b","@"],"z":["b","@"],"F.V":"@","F.K":"b"},"hj":{"a4":["b"],"l":["b"],"f":["b"],"f.E":"b","a4.E":"b"},"dw":{"H":[]},"fw":{"H":[]},"v":{"l":["1"],"f":["1"]},"fQ":{"dF":[]},"bA":{"l":["1"],"f":["1"]},"eT":{"H":[]},"bm":{"H":[]},"aP":{"H":[]},"cK":{"H":[]},"fp":{"H":[]},"dX":{"H":[]},"fW":{"H":[]},"bk":{"H":[]},"f5":{"H":[]},"fK":{"H":[]},"dR":{"H":[]},"hw":{"aS":[]},"eC":{"fZ":[]},"hs":{"fZ":[]},"h9":{"fZ":[]},"jB":{"v":["e"],"l":["e"],"f":["e"]},"l2":{"v":["e"],"l":["e"],"f":["e"]},"l1":{"v":["e"],"l":["e"],"f":["e"]},"jz":{"v":["e"],"l":["e"],"f":["e"]},"l_":{"v":["e"],"l":["e"],"f":["e"]},"jA":{"v":["e"],"l":["e"],"f":["e"]},"l0":{"v":["e"],"l":["e"],"f":["e"]},"jk":{"v":["L"],"l":["L"],"f":["L"]},"jl":{"v":["L"],"l":["L"],"f":["L"]},"bI":{"ck":[]},"eF":{"ck":[]},"cX":{"ck":[]},"h3":{"q2":[]},"eb":{"bB":["1"]}}'))
A.vt(v.typeUniverse,JSON.parse('{"h4":1,"fU":1,"fd":1,"dl":1,"fY":1,"cO":1,"eG":2,"de":1,"cA":1,"cB":1,"cG":1,"bB":1,"bo":1,"hx":1,"e6":1,"e7":1,"er":1,"hb":1,"e8":1,"hm":1,"cT":1,"hu":1,"hy":2,"dE":2,"eo":1,"eB":2,"eZ":1,"f1":2,"df":2,"hf":3,"es":1,"eb":1}'))
var u={f:"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\u03f6\x00\u0404\u03f4 \u03f4\u03f6\u01f6\u01f6\u03f6\u03fc\u01f4\u03ff\u03ff\u0584\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u05d4\u01f4\x00\u01f4\x00\u0504\u05c4\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u0400\x00\u0400\u0200\u03f7\u0200\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u0200\u0200\u0200\u03f7\x00",n:"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",o:"Cannot fire new event. Controller is already firing an event",c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",g:"There was a problem trying to load FontManifest.json"}
var t=(function rtii(){var s=A.a7
return{J:s("bt"),en:s("S"),x:s("da"),A:s("b8"),fd:s("eX"),e8:s("bV"),u:s("f2<~>"),w:s("ae<b,b>"),v:s("ae<b,e>"),M:s("bW<b>"),bR:s("f7<uO>"),Q:s("l<@>"),gT:s("ye"),R:s("bu"),C:s("H"),h4:s("jk"),gN:s("jl"),c2:s("cx"),W:s("c_"),gd:s("c0"),Y:s("ap"),dY:s("dp"),b8:s("yj"),a9:s("I<bz>"),_:s("pV"),dQ:s("jz"),an:s("jA"),gj:s("jB"),c0:s("G"),hf:s("f<@>"),dq:s("o<y6>"),d:s("o<tT>"),V:s("o<f9>"),cd:s("o<ff>"),gb:s("o<c0>"),gp:s("o<I<c_>>"),c8:s("o<I<+(b,ap?)>>"),fG:s("o<I<~>>"),O:s("o<h>"),bA:s("o<af>"),cR:s("o<fz>"),e:s("o<cC>"),P:s("o<q2>"),c7:s("o<z<b,@>>"),G:s("o<m>"),bl:s("o<oJ>"),cO:s("o<oK>"),I:s("o<cb>"),eZ:s("o<+(b,b)>"),do:s("o<+(b,dW)>"),cE:s("o<+data,event,timeStamp(v<cb>,h,aD)>"),ew:s("o<cc>"),eH:s("o<uO>"),E:s("o<yu>"),o:s("o<oP>"),au:s("o<bB<~>>"),s:s("o<b>"),d6:s("o<dW>"),q:s("o<ck>"),r:s("o<@>"),t:s("o<e>"),Z:s("o<e?>"),c:s("o<~()>"),bx:s("o<~(b7)>"),eb:s("o<~(ds)>"),T:s("dt"),m:s("h"),L:s("af"),aU:s("ax<@>"),B:s("yl"),l:s("v<h>"),fO:s("v<z<b,@>>"),j:s("v<@>"),F:s("R<e,b>"),ck:s("z<b,b>"),a:s("z<b,@>"),g6:s("z<b,e>"),f:s("z<@,@>"),cs:s("aj<b,@>"),dT:s("c7"),k:s("cE"),eB:s("ay"),bm:s("bd"),b:s("E"),K:s("m"),g5:s("c9"),f1:s("yo"),fp:s("ys"),fl:s("yt"),bQ:s("+()"),e7:s("+(b,ap?)"),cz:s("fQ"),fF:s("oP"),cJ:s("bz"),gm:s("aS"),N:s("b"),dJ:s("b2"),p:s("kX"),dm:s("J"),eK:s("bm"),h7:s("l_"),bv:s("l0"),go:s("l1"),gc:s("l2"),ak:s("bC"),dw:s("bD<b,b>"),dD:s("fZ"),bG:s("yI"),gO:s("dZ<tS>"),ei:s("aA<b>"),co:s("aA<D>"),h:s("aA<~>"),hd:s("cS"),cl:s("cf<h>"),dO:s("e9<h>"),cK:s("C<b>"),ek:s("C<D>"),eI:s("C<@>"),fJ:s("C<e>"),D:s("C<~>"),hg:s("ee<m?,m?>"),al:s("yM"),cm:s("hr<m?>"),ah:s("ht"),y:s("D"),i:s("L"),z:s("@"),bI:s("@(m)"),U:s("@(m,aS)"),S:s("e"),c3:s("cw?"),gX:s("ap?"),bH:s("I<E>?"),bX:s("h?"),g:s("v<@>?"),c9:s("z<b,@>?"),gw:s("z<@,@>?"),X:s("m?"),ev:s("bi?"),dk:s("b?"),fQ:s("D?"),cD:s("L?"),h6:s("e?"),cg:s("rD?"),n:s("rD"),H:s("~"),ge:s("~()"),fE:s("~(h,h)"),af:s("~(z<b,@>)"),d5:s("~(m)"),da:s("~(m,aS)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.aH=J.G.prototype
B.c=J.o.prototype
B.b=J.cy.prototype
B.d=J.cz.prototype
B.a=J.c2.prototype
B.aI=J.af.prototype
B.aJ=J.dv.prototype
B.a4=A.dG.prototype
B.bx=A.dJ.prototype
B.k=A.bd.prototype
B.a7=J.fL.prototype
B.L=J.bC.prototype
B.af=new A.b7(0,"detached")
B.v=new A.b7(1,"resumed")
B.ag=new A.b7(2,"inactive")
B.ah=new A.b7(3,"hidden")
B.ai=new A.eU(0,"polite")
B.N=new A.eU(1,"assertive")
B.O=new A.eV(1,1)
B.aj=new A.eW(0,"dark")
B.P=new A.eW(1,"light")
B.w=new A.dc(0,"blink")
B.p=new A.dc(1,"webkit")
B.t=new A.dc(2,"firefox")
B.ca=new A.id()
B.ak=new A.ic()
B.al=new A.fd()
B.am=new A.fe()
B.Q=new A.fe()
B.u=new A.jC()
B.R=new A.jD()
B.S=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.an=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.as=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.ao=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.ar=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.aq=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.ap=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.T=function(hooks) { return hooks; }

B.e=new A.jG()
B.f=new A.m()
B.at=new A.fK()
B.cb=new A.kp()
B.i=new A.kF()
B.au=new A.kU()
B.l=new A.l7()
B.C=new A.l9()
B.av=new A.h2()
B.U=new A.lx()
B.aw=new A.lO()
B.h=new A.m8()
B.x=new A.hw()
B.V=new A.bQ(3,"experimentalWebParagraph")
B.W=new A.bX(0,"uninitialized")
B.aA=new A.bX(1,"initializingServices")
B.X=new A.bX(2,"initializedServices")
B.aB=new A.bX(3,"initializingUi")
B.aC=new A.bX(4,"initialized")
B.y=new A.aD(0)
B.aD=new A.aD(2e5)
B.Y=new A.aD(2e6)
B.aE=new A.aD(3e5)
B.aF=new A.aD(3e7)
B.aG=new A.aD(4e6)
B.Z=new A.ds(0,"pointerEvents")
B.D=new A.ds(1,"browserGestures")
B.a_=new A.jH(null)
B.aK=new A.jI(null)
B.m=new A.dx(0,"down")
B.cc=new A.jK(0,"keyboard")
B.aL=new A.aq(B.m,0,0,null,!1)
B.j=new A.dx(1,"up")
B.aM=new A.dx(2,"repeat")
B.aN=s(["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"],t.s)
B.bp=new A.cC("en",null,"US")
B.bf=s([B.bp],t.e)
B.bk=s(["Mon","Tue","Wed","Thu","Fri","Sat","Sun"],t.s)
B.ax=new A.bQ(0,"auto")
B.ay=new A.bQ(1,"full")
B.az=new A.bQ(2,"chromium")
B.bl=s([B.ax,B.ay,B.az,B.V],A.a7("o<bQ>"))
B.a0=s([],t.s)
B.bn=s([],t.q)
B.bm=s([],t.t)
B.n=s([],t.r)
B.bo=s(["pointerdown","pointermove","pointerleave","pointerup","pointercancel","touchstart","touchend","touchmove","touchcancel","mousedown","mousemove","mouseleave","mouseup","wheel"],t.s)
B.a1=new A.k2(0,"modal")
B.bD={in:0,iw:1,ji:2,jw:3,mo:4,aam:5,adp:6,aue:7,ayx:8,bgm:9,bjd:10,ccq:11,cjr:12,cka:13,cmk:14,coy:15,cqu:16,drh:17,drw:18,gav:19,gfx:20,ggn:21,gti:22,guv:23,hrr:24,ibi:25,ilw:26,jeg:27,kgc:28,kgh:29,koj:30,krm:31,ktr:32,kvs:33,kwq:34,kxe:35,kzj:36,kzt:37,lii:38,lmm:39,meg:40,mst:41,mwj:42,myt:43,nad:44,ncp:45,nnx:46,nts:47,oun:48,pcr:49,pmc:50,pmu:51,ppa:52,ppr:53,pry:54,puz:55,sca:56,skk:57,tdu:58,thc:59,thx:60,tie:61,tkk:62,tlw:63,tmp:64,tne:65,tnf:66,tsf:67,uok:68,xba:69,xia:70,xkh:71,xsj:72,ybd:73,yma:74,ymt:75,yos:76,yuu:77}
B.bq=new A.ae(B.bD,["id","he","yi","jv","ro","aas","dz","ktz","nun","bcg","drl","rki","mom","cmr","xch","pij","quh","khk","prs","dev","vaj","gvr","nyc","duz","jal","opa","gal","oyb","tdf","kml","kwv","bmf","dtp","gdj","yam","tvd","dtp","dtp","raq","rmx","cir","mry","vaj","mry","xny","kdz","ngv","pij","vaj","adx","huw","phr","bfy","lcq","prt","pub","hle","oyb","dtp","tpo","oyb","ras","twm","weo","tyj","kak","prs","taj","ema","cax","acn","waw","suj","rki","lrr","mtm","zom","yug"],t.w)
B.bC={Abort:0,Again:1,AltLeft:2,AltRight:3,ArrowDown:4,ArrowLeft:5,ArrowRight:6,ArrowUp:7,AudioVolumeDown:8,AudioVolumeMute:9,AudioVolumeUp:10,Backquote:11,Backslash:12,Backspace:13,BracketLeft:14,BracketRight:15,BrightnessDown:16,BrightnessUp:17,BrowserBack:18,BrowserFavorites:19,BrowserForward:20,BrowserHome:21,BrowserRefresh:22,BrowserSearch:23,BrowserStop:24,CapsLock:25,Comma:26,ContextMenu:27,ControlLeft:28,ControlRight:29,Convert:30,Copy:31,Cut:32,Delete:33,Digit0:34,Digit1:35,Digit2:36,Digit3:37,Digit4:38,Digit5:39,Digit6:40,Digit7:41,Digit8:42,Digit9:43,DisplayToggleIntExt:44,Eject:45,End:46,Enter:47,Equal:48,Esc:49,Escape:50,F1:51,F10:52,F11:53,F12:54,F13:55,F14:56,F15:57,F16:58,F17:59,F18:60,F19:61,F2:62,F20:63,F21:64,F22:65,F23:66,F24:67,F3:68,F4:69,F5:70,F6:71,F7:72,F8:73,F9:74,Find:75,Fn:76,FnLock:77,GameButton1:78,GameButton10:79,GameButton11:80,GameButton12:81,GameButton13:82,GameButton14:83,GameButton15:84,GameButton16:85,GameButton2:86,GameButton3:87,GameButton4:88,GameButton5:89,GameButton6:90,GameButton7:91,GameButton8:92,GameButton9:93,GameButtonA:94,GameButtonB:95,GameButtonC:96,GameButtonLeft1:97,GameButtonLeft2:98,GameButtonMode:99,GameButtonRight1:100,GameButtonRight2:101,GameButtonSelect:102,GameButtonStart:103,GameButtonThumbLeft:104,GameButtonThumbRight:105,GameButtonX:106,GameButtonY:107,GameButtonZ:108,Help:109,Home:110,Hyper:111,Insert:112,IntlBackslash:113,IntlRo:114,IntlYen:115,KanaMode:116,KeyA:117,KeyB:118,KeyC:119,KeyD:120,KeyE:121,KeyF:122,KeyG:123,KeyH:124,KeyI:125,KeyJ:126,KeyK:127,KeyL:128,KeyM:129,KeyN:130,KeyO:131,KeyP:132,KeyQ:133,KeyR:134,KeyS:135,KeyT:136,KeyU:137,KeyV:138,KeyW:139,KeyX:140,KeyY:141,KeyZ:142,KeyboardLayoutSelect:143,Lang1:144,Lang2:145,Lang3:146,Lang4:147,Lang5:148,LaunchApp1:149,LaunchApp2:150,LaunchAssistant:151,LaunchControlPanel:152,LaunchMail:153,LaunchScreenSaver:154,MailForward:155,MailReply:156,MailSend:157,MediaFastForward:158,MediaPause:159,MediaPlay:160,MediaPlayPause:161,MediaRecord:162,MediaRewind:163,MediaSelect:164,MediaStop:165,MediaTrackNext:166,MediaTrackPrevious:167,MetaLeft:168,MetaRight:169,MicrophoneMuteToggle:170,Minus:171,NonConvert:172,NumLock:173,Numpad0:174,Numpad1:175,Numpad2:176,Numpad3:177,Numpad4:178,Numpad5:179,Numpad6:180,Numpad7:181,Numpad8:182,Numpad9:183,NumpadAdd:184,NumpadBackspace:185,NumpadClear:186,NumpadClearEntry:187,NumpadComma:188,NumpadDecimal:189,NumpadDivide:190,NumpadEnter:191,NumpadEqual:192,NumpadMemoryAdd:193,NumpadMemoryClear:194,NumpadMemoryRecall:195,NumpadMemoryStore:196,NumpadMemorySubtract:197,NumpadMultiply:198,NumpadParenLeft:199,NumpadParenRight:200,NumpadSubtract:201,Open:202,PageDown:203,PageUp:204,Paste:205,Pause:206,Period:207,Power:208,PrintScreen:209,PrivacyScreenToggle:210,Props:211,Quote:212,Resume:213,ScrollLock:214,Select:215,SelectTask:216,Semicolon:217,ShiftLeft:218,ShiftRight:219,ShowAllWindows:220,Slash:221,Sleep:222,Space:223,Super:224,Suspend:225,Tab:226,Turbo:227,Undo:228,WakeUp:229,ZoomToggle:230}
B.br=new A.ae(B.bC,[458907,458873,458978,458982,458833,458832,458831,458834,458881,458879,458880,458805,458801,458794,458799,458800,786544,786543,786980,786986,786981,786979,786983,786977,786982,458809,458806,458853,458976,458980,458890,458876,458875,458828,458791,458782,458783,458784,458785,458786,458787,458788,458789,458790,65717,786616,458829,458792,458798,458793,458793,458810,458819,458820,458821,458856,458857,458858,458859,458860,458861,458862,458811,458863,458864,458865,458866,458867,458812,458813,458814,458815,458816,458817,458818,458878,18,19,392961,392970,392971,392972,392973,392974,392975,392976,392962,392963,392964,392965,392966,392967,392968,392969,392977,392978,392979,392980,392981,392982,392983,392984,392985,392986,392987,392988,392989,392990,392991,458869,458826,16,458825,458852,458887,458889,458888,458756,458757,458758,458759,458760,458761,458762,458763,458764,458765,458766,458767,458768,458769,458770,458771,458772,458773,458774,458775,458776,458777,458778,458779,458780,458781,787101,458896,458897,458898,458899,458900,786836,786834,786891,786847,786826,786865,787083,787081,787084,786611,786609,786608,786637,786610,786612,786819,786615,786613,786614,458979,458983,24,458797,458891,458835,458850,458841,458842,458843,458844,458845,458846,458847,458848,458849,458839,458939,458968,458969,458885,458851,458836,458840,458855,458963,458962,458961,458960,458964,458837,458934,458935,458838,458868,458830,458827,458877,458824,458807,458854,458822,23,458915,458804,21,458823,458871,786850,458803,458977,458981,787103,458808,65666,458796,17,20,458795,22,458874,65667,786994],t.v)
B.bB={AVRInput:0,AVRPower:1,Accel:2,Accept:3,Again:4,AllCandidates:5,Alphanumeric:6,AltGraph:7,AppSwitch:8,ArrowDown:9,ArrowLeft:10,ArrowRight:11,ArrowUp:12,Attn:13,AudioBalanceLeft:14,AudioBalanceRight:15,AudioBassBoostDown:16,AudioBassBoostToggle:17,AudioBassBoostUp:18,AudioFaderFront:19,AudioFaderRear:20,AudioSurroundModeNext:21,AudioTrebleDown:22,AudioTrebleUp:23,AudioVolumeDown:24,AudioVolumeMute:25,AudioVolumeUp:26,Backspace:27,BrightnessDown:28,BrightnessUp:29,BrowserBack:30,BrowserFavorites:31,BrowserForward:32,BrowserHome:33,BrowserRefresh:34,BrowserSearch:35,BrowserStop:36,Call:37,Camera:38,CameraFocus:39,Cancel:40,CapsLock:41,ChannelDown:42,ChannelUp:43,Clear:44,Close:45,ClosedCaptionToggle:46,CodeInput:47,ColorF0Red:48,ColorF1Green:49,ColorF2Yellow:50,ColorF3Blue:51,ColorF4Grey:52,ColorF5Brown:53,Compose:54,ContextMenu:55,Convert:56,Copy:57,CrSel:58,Cut:59,DVR:60,Delete:61,Dimmer:62,DisplaySwap:63,Eisu:64,Eject:65,End:66,EndCall:67,Enter:68,EraseEof:69,Esc:70,Escape:71,ExSel:72,Execute:73,Exit:74,F1:75,F10:76,F11:77,F12:78,F13:79,F14:80,F15:81,F16:82,F17:83,F18:84,F19:85,F2:86,F20:87,F21:88,F22:89,F23:90,F24:91,F3:92,F4:93,F5:94,F6:95,F7:96,F8:97,F9:98,FavoriteClear0:99,FavoriteClear1:100,FavoriteClear2:101,FavoriteClear3:102,FavoriteRecall0:103,FavoriteRecall1:104,FavoriteRecall2:105,FavoriteRecall3:106,FavoriteStore0:107,FavoriteStore1:108,FavoriteStore2:109,FavoriteStore3:110,FinalMode:111,Find:112,Fn:113,FnLock:114,GoBack:115,GoHome:116,GroupFirst:117,GroupLast:118,GroupNext:119,GroupPrevious:120,Guide:121,GuideNextDay:122,GuidePreviousDay:123,HangulMode:124,HanjaMode:125,Hankaku:126,HeadsetHook:127,Help:128,Hibernate:129,Hiragana:130,HiraganaKatakana:131,Home:132,Hyper:133,Info:134,Insert:135,InstantReplay:136,JunjaMode:137,KanaMode:138,KanjiMode:139,Katakana:140,Key11:141,Key12:142,LastNumberRedial:143,LaunchApplication1:144,LaunchApplication2:145,LaunchAssistant:146,LaunchCalendar:147,LaunchContacts:148,LaunchControlPanel:149,LaunchMail:150,LaunchMediaPlayer:151,LaunchMusicPlayer:152,LaunchPhone:153,LaunchScreenSaver:154,LaunchSpreadsheet:155,LaunchWebBrowser:156,LaunchWebCam:157,LaunchWordProcessor:158,Link:159,ListProgram:160,LiveContent:161,Lock:162,LogOff:163,MailForward:164,MailReply:165,MailSend:166,MannerMode:167,MediaApps:168,MediaAudioTrack:169,MediaClose:170,MediaFastForward:171,MediaLast:172,MediaPause:173,MediaPlay:174,MediaPlayPause:175,MediaRecord:176,MediaRewind:177,MediaSkip:178,MediaSkipBackward:179,MediaSkipForward:180,MediaStepBackward:181,MediaStepForward:182,MediaStop:183,MediaTopMenu:184,MediaTrackNext:185,MediaTrackPrevious:186,MicrophoneToggle:187,MicrophoneVolumeDown:188,MicrophoneVolumeMute:189,MicrophoneVolumeUp:190,ModeChange:191,NavigateIn:192,NavigateNext:193,NavigateOut:194,NavigatePrevious:195,New:196,NextCandidate:197,NextFavoriteChannel:198,NextUserProfile:199,NonConvert:200,Notification:201,NumLock:202,OnDemand:203,Open:204,PageDown:205,PageUp:206,Pairing:207,Paste:208,Pause:209,PinPDown:210,PinPMove:211,PinPToggle:212,PinPUp:213,Play:214,PlaySpeedDown:215,PlaySpeedReset:216,PlaySpeedUp:217,Power:218,PowerOff:219,PreviousCandidate:220,Print:221,PrintScreen:222,Process:223,Props:224,RandomToggle:225,RcLowBattery:226,RecordSpeedNext:227,Redo:228,RfBypass:229,Romaji:230,STBInput:231,STBPower:232,Save:233,ScanChannelsToggle:234,ScreenModeNext:235,ScrollLock:236,Select:237,Settings:238,ShiftLevel5:239,SingleCandidate:240,Soft1:241,Soft2:242,Soft3:243,Soft4:244,Soft5:245,Soft6:246,Soft7:247,Soft8:248,SpeechCorrectionList:249,SpeechInputToggle:250,SpellCheck:251,SplitScreenToggle:252,Standby:253,Subtitle:254,Super:255,Symbol:256,SymbolLock:257,TV:258,TV3DMode:259,TVAntennaCable:260,TVAudioDescription:261,TVAudioDescriptionMixDown:262,TVAudioDescriptionMixUp:263,TVContentsMenu:264,TVDataService:265,TVInput:266,TVInputComponent1:267,TVInputComponent2:268,TVInputComposite1:269,TVInputComposite2:270,TVInputHDMI1:271,TVInputHDMI2:272,TVInputHDMI3:273,TVInputHDMI4:274,TVInputVGA1:275,TVMediaContext:276,TVNetwork:277,TVNumberEntry:278,TVPower:279,TVRadioService:280,TVSatellite:281,TVSatelliteBS:282,TVSatelliteCS:283,TVSatelliteToggle:284,TVTerrestrialAnalog:285,TVTerrestrialDigital:286,TVTimer:287,Tab:288,Teletext:289,Undo:290,Unidentified:291,VideoModeNext:292,VoiceDial:293,WakeUp:294,Wink:295,Zenkaku:296,ZenkakuHankaku:297,ZoomIn:298,ZoomOut:299,ZoomToggle:300}
B.bs=new A.ae(B.bB,[4294970632,4294970633,4294967553,4294968577,4294968578,4294969089,4294969090,4294967555,4294971393,4294968065,4294968066,4294968067,4294968068,4294968579,4294970625,4294970626,4294970627,4294970882,4294970628,4294970629,4294970630,4294970631,4294970884,4294970885,4294969871,4294969873,4294969872,4294967304,4294968833,4294968834,4294970369,4294970370,4294970371,4294970372,4294970373,4294970374,4294970375,4294971394,4294968835,4294971395,4294968580,4294967556,4294970634,4294970635,4294968321,4294969857,4294970642,4294969091,4294970636,4294970637,4294970638,4294970639,4294970640,4294970641,4294969092,4294968581,4294969093,4294968322,4294968323,4294968324,4294970703,4294967423,4294970643,4294970644,4294969108,4294968836,4294968069,4294971396,4294967309,4294968325,4294967323,4294967323,4294968326,4294968582,4294970645,4294969345,4294969354,4294969355,4294969356,4294969357,4294969358,4294969359,4294969360,4294969361,4294969362,4294969363,4294969346,4294969364,4294969365,4294969366,4294969367,4294969368,4294969347,4294969348,4294969349,4294969350,4294969351,4294969352,4294969353,4294970646,4294970647,4294970648,4294970649,4294970650,4294970651,4294970652,4294970653,4294970654,4294970655,4294970656,4294970657,4294969094,4294968583,4294967558,4294967559,4294971397,4294971398,4294969095,4294969096,4294969097,4294969098,4294970658,4294970659,4294970660,4294969105,4294969106,4294969109,4294971399,4294968584,4294968841,4294969110,4294969111,4294968070,4294967560,4294970661,4294968327,4294970662,4294969107,4294969112,4294969113,4294969114,4294971905,4294971906,4294971400,4294970118,4294970113,4294970126,4294970114,4294970124,4294970127,4294970115,4294970116,4294970117,4294970125,4294970119,4294970120,4294970121,4294970122,4294970123,4294970663,4294970664,4294970665,4294970666,4294968837,4294969858,4294969859,4294969860,4294971402,4294970667,4294970704,4294970715,4294970668,4294970669,4294970670,4294970671,4294969861,4294970672,4294970673,4294970674,4294970705,4294970706,4294970707,4294970708,4294969863,4294970709,4294969864,4294969865,4294970886,4294970887,4294970889,4294970888,4294969099,4294970710,4294970711,4294970712,4294970713,4294969866,4294969100,4294970675,4294970676,4294969101,4294971401,4294967562,4294970677,4294969867,4294968071,4294968072,4294970714,4294968328,4294968585,4294970678,4294970679,4294970680,4294970681,4294968586,4294970682,4294970683,4294970684,4294968838,4294968839,4294969102,4294969868,4294968840,4294969103,4294968587,4294970685,4294970686,4294970687,4294968329,4294970688,4294969115,4294970693,4294970694,4294969869,4294970689,4294970690,4294967564,4294968588,4294970691,4294967569,4294969104,4294969601,4294969602,4294969603,4294969604,4294969605,4294969606,4294969607,4294969608,4294971137,4294971138,4294969870,4294970692,4294968842,4294970695,4294967566,4294967567,4294967568,4294970697,4294971649,4294971650,4294971651,4294971652,4294971653,4294971654,4294971655,4294970698,4294971656,4294971657,4294971658,4294971659,4294971660,4294971661,4294971662,4294971663,4294971664,4294971665,4294971666,4294971667,4294970699,4294971668,4294971669,4294971670,4294971671,4294971672,4294971673,4294971674,4294971675,4294967305,4294970696,4294968330,4294967297,4294970700,4294971403,4294968843,4294970701,4294969116,4294969117,4294968589,4294968590,4294970702],t.v)
B.a5={}
B.bt=new A.ae(B.a5,[],t.w)
B.z=new A.ae(B.a5,[],A.a7("ae<b,@>"))
B.b0=s([42,null,null,8589935146],t.Z)
B.b1=s([43,null,null,8589935147],t.Z)
B.b2=s([45,null,null,8589935149],t.Z)
B.b3=s([46,null,null,8589935150],t.Z)
B.b4=s([47,null,null,8589935151],t.Z)
B.b5=s([48,null,null,8589935152],t.Z)
B.b6=s([49,null,null,8589935153],t.Z)
B.b7=s([50,null,null,8589935154],t.Z)
B.b8=s([51,null,null,8589935155],t.Z)
B.b9=s([52,null,null,8589935156],t.Z)
B.ba=s([53,null,null,8589935157],t.Z)
B.bb=s([54,null,null,8589935158],t.Z)
B.bc=s([55,null,null,8589935159],t.Z)
B.bd=s([56,null,null,8589935160],t.Z)
B.be=s([57,null,null,8589935161],t.Z)
B.bg=s([8589934852,8589934852,8589934853,null],t.Z)
B.aQ=s([4294967555,null,4294967555,null],t.Z)
B.aR=s([4294968065,null,null,8589935154],t.Z)
B.aS=s([4294968066,null,null,8589935156],t.Z)
B.aT=s([4294968067,null,null,8589935158],t.Z)
B.aU=s([4294968068,null,null,8589935160],t.Z)
B.aZ=s([4294968321,null,null,8589935157],t.Z)
B.bh=s([8589934848,8589934848,8589934849,null],t.Z)
B.aP=s([4294967423,null,null,8589935150],t.Z)
B.aV=s([4294968069,null,null,8589935153],t.Z)
B.aO=s([4294967309,null,null,8589935117],t.Z)
B.aW=s([4294968070,null,null,8589935159],t.Z)
B.b_=s([4294968327,null,null,8589935152],t.Z)
B.bi=s([8589934854,8589934854,8589934855,null],t.Z)
B.aX=s([4294968071,null,null,8589935155],t.Z)
B.aY=s([4294968072,null,null,8589935161],t.Z)
B.bj=s([8589934850,8589934850,8589934851,null],t.Z)
B.a2=new A.dq(["*",B.b0,"+",B.b1,"-",B.b2,".",B.b3,"/",B.b4,"0",B.b5,"1",B.b6,"2",B.b7,"3",B.b8,"4",B.b9,"5",B.ba,"6",B.bb,"7",B.bc,"8",B.bd,"9",B.be,"Alt",B.bg,"AltGraph",B.aQ,"ArrowDown",B.aR,"ArrowLeft",B.aS,"ArrowRight",B.aT,"ArrowUp",B.aU,"Clear",B.aZ,"Control",B.bh,"Delete",B.aP,"End",B.aV,"Enter",B.aO,"Home",B.aW,"Insert",B.b_,"Meta",B.bi,"PageDown",B.aX,"PageUp",B.aY,"Shift",B.bj],A.a7("dq<b,v<e?>>"))
B.bA={node_monitor:0,venues:1,client_manager:2,booking_manager:3,documents:4,music_manager:5,user_management:6,network_users:7,profile:8,commerce_admin:9,treatment_notes:10,site_configurator:11,availability_editor:12,schedule_calendar:13,timeline_manager:14,server_log_viewer:15,website_traffic_analytics:16,page_sections:17,reputation_trust:18,messages:19,digital_commons:20,remote_admin:21,diagnostics:22,workflow_board:23,asset_schedule:24,catalog_list:25,driver_ledger:26,floorplan:27,folio_view:28,gate_log:29,grant_board:30,housekeeping:31,ledger_view:32,odontogram:33,asset_library:34,release_dates:35,pencraft_board:36,order_list:37,recall_list:38,store_cart:39,node_console:40,website_requests:41,websites:42,network_stat_card:43,office_doc_form:44,office_doc_row:45,office_note_row:46,office_task_row:47,office_pick_row:48,office_pick_bind_row:49,office_order_row:50,office_slot_row:51,office_ledger_row:52,office_subscriber_row:53,office_conv_row:54,office_meeting_form:55,office_slot_input_row:56,office_event_form:57,office_shipment_form:58,office_cons_row:59,office_subscriber_form:60,office_ledger_form:61,office_venue_form:62,office_project_form:63,office_chat_msg:64,office_assembly_row:65,office_poll_card:66,office_call_panel:67,office_call_room_row:68,bulletin_post_row:69}
B.bu=new A.ae(B.bA,['<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">\n  <button type="button" class="tab-button active" data-tab="nodes">Nodes</button>\n  <button type="button" class="tab-button" data-tab="summary">Summary</button>\n  <button type="button" class="tab-button" data-tab="topology">Topology</button>\n  <button type="button" class="tab-button" data-tab="histogram">Member reputation</button>\n</div>\n\n<div data-tab-pane="nodes">\n  {{#if nodes.self}}\n  <div class="content-item-meta" style="margin-bottom:8px;">\n    This host: {{nodes.self.host}} \xb7 uptime {{nodes.self.uptime_label}}\n  </div>\n  {{/if}}\n  <div style="margin-bottom:8px;">\n    <select data-set="seen" data-refresh style="padding:4px 8px;font-size:0.78rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n      <option value="all">All nodes</option>\n      <option value="online">Online only</option>\n      <option value="offline">Offline only</option>\n    </select>\n  </div>\n  {{#each nodes.nodes}}\n  <div class="content-item" style="margin-bottom:6px;">\n    <div class="content-item-title">{{display_name}}</div>\n    <div class="content-item-meta">\n      {{address}}:{{port}} \xb7 {{access_level}} \xb7 \u2605{{reputation_score}}\n      {{#if trust_label}}\xb7 trust {{trust_label}}{{/if}}\n      \xb7 {{geographic_region}}\n      \xb7 <span class="nm-status nm-status-{{status}}">{{status}}</span>\n      \xb7 seen {{last_seen_label}}\n    </div>\n  </div>\n  {{else}}\n  <div class="content-item-meta">No nodes to show for this filter.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="summary" style="display:none;">\n  <div style="display:flex;gap:12px;margin-bottom:16px;">\n    <div class="content-item" style="flex:1;text-align:center;">\n      <div style="font-size:1.6rem;font-weight:bold;">{{summary.nodes.total}}</div>\n      <div class="content-item-meta">Total nodes</div>\n    </div>\n    <div class="content-item" style="flex:1;text-align:center;">\n      <div style="font-size:1.6rem;font-weight:bold;">{{summary.nodes.active}}</div>\n      <div class="content-item-meta">Active</div>\n    </div>\n    <div class="content-item" style="flex:1;text-align:center;">\n      <div style="font-size:1.6rem;font-weight:bold;">{{summary.nodes.recently_seen_24h}}</div>\n      <div class="content-item-meta">Seen 24h</div>\n    </div>\n  </div>\n  <div style="display:flex;gap:12px;margin-bottom:16px;">\n    <div class="content-item" style="flex:1;text-align:center;">\n      <div style="font-size:1.6rem;font-weight:bold;">{{summary.trust_relationships.active}}</div>\n      <div class="content-item-meta">Active trust</div>\n    </div>\n    <div class="content-item" style="flex:1;text-align:center;">\n      <div style="font-size:1.6rem;font-weight:bold;">{{summary.trust_relationships.total}}</div>\n      <div class="content-item-meta">Total trust</div>\n    </div>\n  </div>\n  <h4>Member reputation tiers</h4>\n  <table class="data-table">\n    {{#each summary.reputation_distribution_rows}}\n    <tr><td>{{tier}}</td><td>{{count}}</td></tr>\n    {{/each}}\n  </table>\n</div>\n\n<div data-tab-pane="topology" style="display:none;">\n  <h4>Active nodes ({{topology.nodes.length}})</h4>\n  {{#each topology.nodes}}\n  <div class="content-item" style="margin-bottom:6px;">\n    <div class="content-item-title">{{label}}</div>\n    <div class="content-item-meta">{{tier}} \xb7 \u2605{{reputation}} \xb7 {{region}}</div>\n  </div>\n  {{else}}\n  <div class="content-item-meta">No active nodes.</div>\n  {{/each}}\n  <h4 style="margin-top:16px;">Trust edges ({{topology.edges.length}})</h4>\n  {{#each topology.edges}}\n  <div class="content-item" style="margin-bottom:6px;">\n    <div class="content-item-meta">{{from_label}} \u2192 {{to_label}} \xb7 trust {{weight}}</div>\n  </div>\n  {{else}}\n  <div class="content-item-meta">No active trust relationships.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="histogram" style="display:none;">\n  <p class="content-item-meta" style="margin-bottom:8px;">Network member reputation scores (users, not nodes).</p>\n  {{#each histogram.histogram_rows}}\n  <div style="display:flex;align-items:center;gap:8px;margin-bottom:6px;">\n    <span style="width:64px;font-size:0.8rem;">{{bucket}}</span>\n    <div style="flex:1;background:var(--surface-2,#eee);border-radius:3px;">\n      <div style="width:{{pct}}%;height:16px;background:var(--primary);border-radius:3px;"></div>\n    </div>\n    <span style="width:40px;text-align:right;font-size:0.8rem;">{{count}}</span>\n  </div>\n  {{else}}\n  <div class="content-item-meta">No reputation data.</div>\n  {{/each}}\n</div>\n','<input type="search" data-set="q" data-refresh\n  placeholder="Search venues\u2026"\n  style="width:100%;margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n\n<details data-form style="margin-bottom:10px;">\n  <summary style="cursor:pointer;font-size:0.85rem;">+ New venue</summary>\n  <div style="display:flex;flex-direction:column;gap:6px;margin-top:8px;">\n    <input name="name" type="text" placeholder="Name *" class="venues-input">\n    <input name="location" type="text" placeholder="Location (city, region)">\n    <input name="address" type="text" placeholder="Address">\n    <input name="notes" type="text" placeholder="Notes">\n    <input type="hidden" name="status" value="active">\n    <div>\n      <button type="button" class="trellis-btn trellis-btn-sm"\n        data-post="/admin/venues" data-collect>Create venue</button>\n    </div>\n  </div>\n</details>\n\n{{#each venues.data}}\n<div class="venues-row" style="margin-bottom:8px;">\n  <div style="display:flex;align-items:center;gap:8px;">\n    <strong>{{name}}</strong>\n    <span class="venues-status-tag" style="font-size:0.7rem;opacity:0.7;">{{status}}</span>\n  </div>\n  <div class="venues-row-meta" style="font-size:0.78rem;opacity:0.75;">\n    {{location}}{{#if location}}{{#if address}} \xb7 {{/if}}{{/if}}{{address}}\n  </div>\n  <div style="display:flex;gap:6px;margin-top:4px;">\n    {{#ifeq status active}}\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-method="PUT" data-post="/admin/venues/{{id}}"\n      data-body=\'{"status":"archived"}\'>Archive</button>\n    {{/ifeq}}\n    {{#ifeq status archived}}\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-method="PUT" data-post="/admin/venues/{{id}}"\n      data-body=\'{"status":"active"}\'>Restore</button>\n    {{/ifeq}}\n    <button type="button" class="trellis-btn trellis-btn-sm venues-delete"\n      data-method="DELETE" data-post="/admin/venues/{{id}}"\n      data-confirm="Delete this venue?">Delete</button>\n  </div>\n</div>\n{{else}}\n<p class="venues-empty" style="opacity:0.7;">No venues yet.</p>\n{{/each}}\n','<div data-detail-scope>\n  {{#if providers}}\n  <select data-set="pid" data-refresh\n    style="width:100%;margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    {{#each providers}}<option value="{{id}}">{{name}}</option>{{/each}}\n  </select>\n  {{else}}\n  <p class="client-manager-note" style="opacity:0.7;">No booking provider yet \u2014 finish setup to manage clients.</p>\n  {{/if}}\n\n  {{#each clients.clients}}\n  <div class="client-manager-row" style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <div style="flex:1;min-width:0;">\n      <div style="font-size:0.9rem;font-weight:600;">{{name}}</div>\n      <div style="font-size:0.72rem;opacity:0.65;">\n        {{appointments}} appts \xb7 last {{last_visit_label}} \xb7 next {{next_visit_label}}\n      </div>\n    </div>\n    <span style="font-size:0.7rem;padding:1px 6px;border-radius:8px;border:1px solid rgba(128,128,128,0.4);opacity:0.8;">\n      {{#ifeq intake_status submitted}}intake \u2713{{else}}{{intake_status}}{{/ifeq}}\n    </span>\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-detail="/booking/admin/intake?provider_id={{pid}}&client_user_id={{client_user_id}}">Intake</button>\n  </div>\n  {{else}}\n  {{#if providers}}<p class="client-manager-note" style="opacity:0.7;">No clients yet.</p>{{/if}}\n  {{/each}}\n\n  <div data-detail-out style="margin-top:12px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;display:none;"></div>\n</div>\n','{{#if providers}}\n<select data-set="pid" data-refresh\n  style="width:100%;margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n  {{#each providers}}<option value="{{id}}">{{name}}</option>{{/each}}\n</select>\n{{else}}\n<p class="booking-manager-note" style="opacity:0.7;">No booking provider yet \u2014 finish setup to start taking appointments.</p>\n{{/if}}\n\n{{#each appointments.appointments}}\n<div class="booking-manager-row" style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n  <div style="min-width:110px;font-size:0.85rem;">{{when_label}}</div>\n  <div style="flex:1;min-width:0;">\n    <div style="font-size:0.9rem;font-weight:600;">{{client_name}} \xb7 {{service_name}}</div>\n    <div style="font-size:0.72rem;opacity:0.65;">{{status}}{{#if intake_label}} \xb7 {{intake_label}}{{/if}}</div>\n  </div>\n  {{#ifeq status booked}}\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"confirmed"}\'>Confirm</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"completed"}\'>Complete</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"no_show"}\'>No-show</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"cancelled"}\'>Cancel</button>\n  {{/ifeq}}\n  {{#ifeq status confirmed}}\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"completed"}\'>Complete</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"no_show"}\'>No-show</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"cancelled"}\'>Cancel</button>\n  {{/ifeq}}\n  {{#ifeq intake_status required}}\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"intake_status":"waived"}\'>Waive intake</button>\n  {{/ifeq}}\n</div>\n{{else}}\n{{#if providers}}<p class="booking-manager-note" style="opacity:0.7;">No appointments scheduled.</p>{{/if}}\n{{/each}}\n','{{#if providers}}\n<div style="display:flex;gap:6px;margin-bottom:8px;flex-wrap:wrap;">\n  <select data-set="pid" data-refresh\n    style="flex:1;min-width:120px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    {{#each providers}}<option value="{{id}}">{{name}}</option>{{/each}}\n  </select>\n  <select data-set="cid" data-refresh\n    style="flex:1;min-width:120px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    <option value="">All clients</option>\n    {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}\n  </select>\n</div>\n\n<details style="margin-bottom:10px;">\n  <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ Upload</summary>\n  <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n    <input type="file" name="file" data-file="file" style="width:100%;margin-bottom:6px;">\n    <input type="text" name="title" placeholder="Title (defaults to filename)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n    <select name="client_user_id" style="width:100%;margin-bottom:6px;">\n      <option value="">Practice-wide (all clients)</option>\n      {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}\n    </select>\n    <label style="font-size:0.8rem;display:flex;gap:6px;align-items:center;margin-bottom:8px;">\n      <input type="checkbox" name="shared_with_client"> Share with client\n    </label>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-upload="/booking/admin/documents">Upload</button>\n  </div>\n</details>\n{{else}}\n<p class="documents-note" style="opacity:0.7;">No booking provider yet \u2014 finish setup to manage documents.</p>\n{{/if}}\n\n{{#each documents.documents}}\n<div class="documents-row" data-form style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n  <div style="flex:1;min-width:0;">\n    <div style="font-size:0.85rem;font-weight:600;">{{title}}</div>\n    <div style="font-size:0.72rem;opacity:0.65;">\n      {{filename}} \xb7 {{size_label}} \xb7 {{#if client_name}}{{client_name}}{{else}}practice-wide{{/if}}\n    </div>\n  </div>\n  <label title="Share with client" style="display:flex;align-items:center;">\n    <input type="checkbox" name="shared_with_client" {{#if shared_with_client}}checked{{/if}}>\n  </label>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PUT" data-collect data-post="/booking/admin/documents/{{id}}">Save</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-download="/booking/documents/{{id}}/download"\n    data-download-as="{{filename}}">Download</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="DELETE" data-post="/booking/documents/{{id}}"\n    data-confirm="Delete this document?">Delete</button>\n</div>\n{{else}}\n{{#if providers}}<p class="documents-note" style="opacity:0.7;">No documents yet.</p>{{/if}}\n{{/each}}\n','<div data-tab="tracks" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Tracks</div>\n<div data-tab="milestones" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Milestones</div>\n<div data-tab="links" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Song \u2194 Project</div>\n\n<div data-tab-pane="tracks" style="display:none;">\n  <div data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">\n    <input name="song_slug" placeholder="song slug *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="name" placeholder="track name" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="track_type" placeholder="type (master/stem/mixdown/alternate)" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="url" placeholder="file URL / path *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="meta" placeholder="duration,bpm,key (e.g. 3:45,120,Amin)" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/song-tracks">Add track</button>\n  </div>\n  {{#each tracks.data}}\n  <div class="music-manager-row" style="padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n    <div style="font-size:0.85rem;font-weight:600;">{{song_slug}} \u2014 {{#if name}}{{name}}{{else}}{{track_type}}{{/if}}</div>\n    <div style="font-size:0.72rem;opacity:0.65;">\n      {{track_type}}{{#if duration}} \xb7 {{duration}}{{/if}}{{#if bpm}} \xb7 {{bpm}} bpm{{/if}}{{#if key}} \xb7 {{key}}{{/if}}{{#if status}} \xb7 {{status}}{{/if}}\n    </div>\n    <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n      data-method="DELETE" data-post="/admin/song-tracks/{{id}}"\n      data-confirm="Delete this track?">Delete</button>\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No tracks yet.</p>{{/each}}\n</div>\n\n<div data-tab-pane="milestones" style="display:none;">\n  <div data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">\n    <input name="project_slug" placeholder="project slug *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="title" placeholder="title *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="due_date" placeholder="due date (YYYY-MM-DD)" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-body=\'{"status":"pending"}\' data-collect data-post="/admin/milestones">Add milestone</button>\n  </div>\n  {{#each milestones.data}}\n  <div class="music-manager-row" style="padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n    <div style="font-size:0.85rem;font-weight:600;">{{project_slug}} \u2014 {{title}}</div>\n    <div style="font-size:0.72rem;opacity:0.65;">\n      {{#if due_date}}{{due_date}}{{/if}}{{#if status}} \xb7 {{status}}{{/if}}\n    </div>\n    <div style="display:flex;gap:6px;margin-top:4px;">\n      {{#ifeq status pending}}\n      <button type="button" class="trellis-btn trellis-btn-sm"\n        data-method="PUT" data-post="/admin/milestones/{{id}}"\n        data-body=\'{"status":"in_progress"}\'>\u2192 in_progress</button>\n      {{/ifeq}}\n      {{#ifeq status in_progress}}\n      <button type="button" class="trellis-btn trellis-btn-sm"\n        data-method="PUT" data-post="/admin/milestones/{{id}}"\n        data-body=\'{"status":"complete"}\'>\u2192 complete</button>\n      {{/ifeq}}\n      {{#ifeq status complete}}\n      <button type="button" class="trellis-btn trellis-btn-sm"\n        data-method="PUT" data-post="/admin/milestones/{{id}}"\n        data-body=\'{"status":"pending"}\'>\u2192 pending</button>\n      {{/ifeq}}\n      <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n        data-method="DELETE" data-post="/admin/milestones/{{id}}"\n        data-confirm="Delete this milestone?">Delete</button>\n    </div>\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No milestones yet.</p>{{/each}}\n</div>\n\n<div data-tab-pane="links" style="display:none;">\n  <div data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">\n    <input name="song_slug" placeholder="song slug *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="project_slug" placeholder="project slug *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="role" placeholder="role (single/b-side/demo)" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/song-projects">Link</button>\n  </div>\n  {{#each links.data}}\n  <div class="music-manager-row" style="display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n    <div style="flex:1;min-width:0;">\n      <div style="font-size:0.85rem;font-weight:600;">{{song_slug}} \u2194 {{project_slug}}</div>\n      {{#if role}}<div style="font-size:0.72rem;opacity:0.65;">{{role}}</div>{{/if}}\n    </div>\n    <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n      data-method="DELETE" data-confirm="Unlink this song and project?"\n      data-post="/admin/song-projects?song_slug={{song_slug}}&project_slug={{project_slug}}">Unlink</button>\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No song-project links yet.</p>{{/each}}\n</div>\n','<div data-detail-scope>\n  <div style="display:flex;gap:8px;align-items:center;padding:4px 0 10px;">\n    <input type="search" data-set="q" data-refresh autocomplete="off" placeholder="Search\u2026"\n      style="flex:1;padding:6px 10px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">\n    <select data-set="role" data-refresh\n      style="padding:6px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">\n      <option value="">All roles</option>\n      {{#each users.assignable_roles}}<option value="{{.}}">{{.}}</option>{{/each}}\n    </select>\n  </div>\n\n  <table class="data-table" style="width:100%;border-collapse:collapse;font-size:0.85rem;">\n    <thead>\n      <tr style="text-align:left;opacity:0.7;">\n        <th style="padding:4px 6px;">ID</th><th style="padding:4px 6px;">Name</th>\n        <th style="padding:4px 6px;">Email</th><th style="padding:4px 6px;">Role</th>\n        <th style="padding:4px 6px;">Org tier</th>\n        <th style="padding:4px 6px;">Actions</th>\n      </tr>\n    </thead>\n    <tbody>\n      {{#each users.data}}\n      <tr style="border-top:1px solid rgba(128,128,128,0.12);">\n        <td style="padding:6px;">{{id}}</td>\n        <td style="padding:6px;">{{name}}</td>\n        <td style="padding:6px;">{{email}}</td>\n        <td style="padding:6px;" data-form>\n          <div style="display:flex;gap:4px;align-items:center;">\n            <select name="role" style="padding:3px 6px;font-size:0.8rem;">\n              {{#each role_options}}<option value="{{value}}" {{#if selected}}selected{{/if}}>{{value}}</option>{{/each}}\n            </select>\n            <button type="button" class="trellis-btn trellis-btn-sm"\n              data-method="PUT" data-collect data-post="/users/{{id}}/role">Set</button>\n          </div>\n        </td>\n        <td style="padding:6px;" data-form>\n          <div style="display:flex;gap:4px;align-items:center;">\n            <select name="org_tier" style="padding:3px 6px;font-size:0.8rem;">\n              {{#each tier_options}}<option value="{{value}}" {{#if selected}}selected{{/if}}>{{label}}</option>{{/each}}\n            </select>\n            <button type="button" class="trellis-btn trellis-btn-sm"\n              data-method="PUT" data-collect data-post="/users/{{id}}/tier">Set</button>\n          </div>\n        </td>\n        <td style="padding:6px;">\n          <button type="button" class="trellis-btn trellis-btn-sm" title="View permissions"\n            data-detail="/users/{{id}}/permissions">\ud83d\udd11</button>\n          <button type="button" class="trellis-btn trellis-btn-sm"\n            data-method="PUT" data-prompt="Permissions for {{email}} (comma-separated):"\n            data-prompt-field="permissions" data-post="/users/{{id}}/permissions">Perms</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" title="Grant badge"\n            data-method="PUT" data-prompt="Badge to grant {{email}}:"\n            data-prompt-field="badge" data-post="/users/{{id}}/badges">Badge</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" title="Revoke badge"\n            data-method="DELETE" data-prompt="Badge to revoke from {{email}}:"\n            data-prompt-field="badge" data-post="/users/{{id}}/badges">Revoke</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n            data-method="DELETE" data-post="/users/{{id}}"\n            data-confirm="Delete user {{email}}?">Delete</button>\n        </td>\n      </tr>\n      {{else}}<tr><td colspan="6" style="padding:12px;opacity:0.7;">No users match the current filters.</td></tr>{{/each}}\n    </tbody>\n  </table>\n\n  <div data-detail-out style="margin-top:10px;display:none;"></div>\n\n  <details style="margin-top:14px;">\n    <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ Add User</summary>\n    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;display:flex;gap:6px;flex-wrap:wrap;">\n      <input name="name" placeholder="Name *" required style="padding:5px 8px;font-size:0.8rem;min-width:140px;">\n      <input name="email" type="email" autocomplete="off" placeholder="Email *" required style="padding:5px 8px;font-size:0.8rem;min-width:180px;">\n      <input name="password" type="password" autocomplete="new-password" placeholder="Password *" required style="padding:5px 8px;font-size:0.8rem;min-width:140px;">\n      <input name="password_confirmation" type="password" autocomplete="new-password" placeholder="Confirm password *" required style="padding:5px 8px;font-size:0.8rem;min-width:140px;">\n      <select name="role" style="padding:5px 8px;font-size:0.8rem;">\n        {{#each users.assignable_roles}}<option value="{{.}}">{{.}}</option>{{/each}}\n      </select>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/users">Create</button>\n    </div>\n  </details>\n</div>\n','<div>\n  <div style="display:flex;gap:8px;align-items:center;padding:4px 0 10px;flex-wrap:wrap;">\n    <input type="search" data-set="q" data-refresh autocomplete="off" placeholder="Search\u2026"\n      style="flex:1;min-width:160px;padding:6px 10px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">\n    <select data-set="node_id" data-refresh\n      style="padding:6px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">\n      <option value="">All nodes</option>\n      {{#each nodes.nodes}}<option value="{{id}}">{{display_name}}</option>{{/each}}\n    </select>\n    <select data-set="developer" data-refresh\n      style="padding:6px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">\n      <option value="">All users</option>\n      <option value="1">Developers</option>\n      <option value="0">Non-developers</option>\n    </select>\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-method="POST" data-post="/admin/network/users/sync"\n      data-confirm="Sync the user directory from all reachable nodes?">\u27f3 Sync now</button>\n  </div>\n\n  <table class="data-table" style="width:100%;border-collapse:collapse;font-size:0.85rem;">\n    <thead>\n      <tr style="text-align:left;opacity:0.7;">\n        <th style="padding:4px 6px;">Node</th><th style="padding:4px 6px;">Name</th>\n        <th style="padding:4px 6px;">Email</th><th style="padding:4px 6px;">Role</th>\n        <th style="padding:4px 6px;">Developer</th><th style="padding:4px 6px;">Last active</th>\n        <th style="padding:4px 6px;">Actions</th>\n      </tr>\n    </thead>\n    <tbody>\n      {{#each users.data}}\n      <tr style="border-top:1px solid rgba(128,128,128,0.12);">\n        <td style="padding:6px;">{{node.display_name}}</td>\n        <td style="padding:6px;">{{name}}</td>\n        <td style="padding:6px;">{{email}}</td>\n        <td style="padding:6px;">\n          <select data-change-post="/admin/network/users/{{id}}/role" data-change-field="role"\n            style="padding:3px 6px;font-size:0.8rem;">\n            <option value="user" {{#ifeq role user}}selected{{/ifeq}}>user</option>\n            <option value="admin" {{#ifeq role admin}}selected{{/ifeq}}>admin</option>\n          </select>\n        </td>\n        <td style="padding:6px;">\n          <select data-change-post="/admin/network/users/{{id}}/developer" data-change-field="is_developer"\n            style="padding:3px 6px;font-size:0.8rem;">\n            {{#if is_developer}}\n            <option value="1" selected>Developer</option><option value="0">User</option>\n            {{else}}\n            <option value="0" selected>User</option><option value="1">Developer</option>\n            {{/if}}\n          </select>\n        </td>\n        <td style="padding:6px;font-size:0.8rem;opacity:0.8;">{{last_activity}}</td>\n        <td style="padding:6px;">\n          <button type="button" class="trellis-btn trellis-btn-sm"\n            data-method="POST"\n            data-prompt="New password for {{email}} on {{node.display_name}} (min 8 chars):"\n            data-prompt-field="password"\n            data-post="/admin/network/users/{{id}}/reset-password"\n            data-confirm="Reset {{email}}\'s password? They will be signed out everywhere.">Reset</button>\n        </td>\n      </tr>\n      {{else}}<tr><td colspan="7" style="padding:12px;opacity:0.7;">No network users yet \u2014 run \u201cSync now\u201d or wait for the hourly sync.</td></tr>{{/each}}\n    </tbody>\n  </table>\n  <div style="margin-top:8px;font-size:0.75rem;opacity:0.6;">\n    Directory mirrors remote_admin nodes \u2014 credentials stay on each node; role and password actions are proxied to the user\'s home node.\n  </div>\n</div>\n','<div data-form>\n  {{#each schema.profile_fields}}\n    {{#ifeq type image}}\n    <div style="margin-bottom:14px;text-align:center;">\n      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>\n      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:6px;">{{description}}</div>{{/if}}\n      <img src="{{#if user.avatar_url}}{{user.avatar_url}}{{else}}/assets/user/blank_avatar.jpg{{/if}}"\n        style="width:100px;height:100px;object-fit:cover;border-radius:4px;margin-bottom:8px;">\n      <div style="display:flex;gap:6px;justify-content:center;flex-wrap:wrap;">\n        {{#if user.avatar_url}}\n        <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n          data-method="DELETE" data-post="/profile/avatar">Remove Avatar</button>\n        {{/if}}\n        <details style="display:inline-block;">\n          <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">Upload New Avatar</summary>\n          <div style="margin-top:6px;">\n            <input type="file" name="avatar" data-file="avatar" accept="image/*" style="font-size:0.8rem;">\n            <button type="button" class="trellis-btn trellis-btn-sm" data-upload="/profile/avatar">Upload</button>\n          </div>\n        </details>\n        <details style="display:inline-block;">\n          <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">Choose from Existing</summary>\n          <div style="margin-top:6px;display:flex;gap:6px;flex-wrap:wrap;">\n            {{#each assets}}\n            <div style="text-align:center;">\n              <img src="{{url}}" style="width:48px;height:48px;object-fit:cover;border-radius:4px;display:block;">\n              <button type="button" class="trellis-btn trellis-btn-sm"\n                data-method="POST" data-post="/profile/avatar/set"\n                data-body=\'{"asset_id":{{id}}}\'>Use</button>\n            </div>\n            {{else}}<span style="font-size:0.8rem;opacity:0.6;">No image assets found.</span>{{/each}}\n          </div>\n        </details>\n      </div>\n    </div>\n    {{else}}\n    {{#ifeq type textarea}}\n    <div style="margin-bottom:12px;">\n      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>\n      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}\n      <textarea name="{{name}}" class="trellis-input"\n        style="width:100%;min-height:80px;box-sizing:border-box;"{{#if maxLength}} maxlength="{{maxLength}}"{{/if}}>{{value}}</textarea>\n    </div>\n    {{else}}\n    {{#ifeq type url}}\n    <div style="margin-bottom:12px;">\n      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>\n      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}\n      <input type="url" name="{{name}}" value="{{value}}" class="trellis-input" style="width:100%;box-sizing:border-box;">\n    </div>\n    {{else}}\n    {{#ifeq type email}}\n    <div style="margin-bottom:12px;">\n      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>\n      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}\n      <input type="email" name="{{name}}" value="{{value}}" class="trellis-input" style="width:100%;box-sizing:border-box;">\n    </div>\n    {{else}}\n    <div style="margin-bottom:12px;">\n      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>\n      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}\n      <input type="text" name="{{name}}" value="{{value}}" class="trellis-input" style="width:100%;box-sizing:border-box;">\n    </div>\n    {{/ifeq}}\n    {{/ifeq}}\n    {{/ifeq}}\n    {{/ifeq}}\n  {{/each}}\n\n  <div style="margin-bottom:12px;">\n    <label style="display:block;margin-bottom:4px;">Name *</label>\n    <input type="text" name="name" value="{{user.name}}" required class="trellis-input" style="width:100%;box-sizing:border-box;">\n  </div>\n  <div style="margin-bottom:12px;">\n    <label style="display:block;margin-bottom:4px;">Email *</label>\n    <input type="email" name="email" value="{{user.email}}" required class="trellis-input" style="width:100%;box-sizing:border-box;">\n  </div>\n  <div style="margin-bottom:12px;">\n    <label style="display:block;margin-bottom:4px;">New password (leave blank to keep)</label>\n    <input type="password" name="password" autocomplete="new-password" class="trellis-input" style="width:100%;box-sizing:border-box;">\n  </div>\n  <div style="margin-bottom:12px;">\n    <label style="display:block;margin-bottom:4px;">Confirm new password</label>\n    <input type="password" name="password_confirmation" autocomplete="new-password" class="trellis-input" style="width:100%;box-sizing:border-box;">\n  </div>\n\n  <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n    data-method="PUT" data-post="/auth/profile">Save Profile</button>\n</div>\n','<div data-tab="orders" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Orders</div>\n<div data-tab="donations" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Donations</div>\n<div data-tab="settings" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Payment links</div>\n\n<div data-tab-pane="orders" style="display:none;">\n  <select data-set="sale_status" data-refresh\n    style="margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    <option value="">All statuses</option>\n    <option value="pending">pending</option>\n    <option value="paid">paid</option>\n    <option value="fulfilled">fulfilled</option>\n    <option value="refunded">refunded</option>\n  </select>\n  {{#each sales.data}}\n  <div class="commerce-admin-row" data-form style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <div style="display:flex;justify-content:space-between;">\n      <strong style="font-size:0.85rem;">{{merch_slug}} \xd7{{quantity}}</strong>\n      <span style="font-size:0.85rem;">{{total_label}}</span>\n    </div>\n    <div style="font-size:0.72rem;opacity:0.65;">\n      {{#if customer_info.name}}{{customer_info.name}}{{else}}Customer{{/if}}{{#if customer_info.email}} &lt;{{customer_info.email}}&gt;{{/if}}\n      \xb7 {{status}} \xb7 {{fulfillment_status}}{{#if sale_date}} \xb7 {{sale_date}}{{/if}}\n    </div>\n    <div style="display:flex;gap:6px;margin-top:4px;align-items:center;">\n      <select name="status" style="padding:3px 6px;font-size:0.8rem;">\n        <option value="pending"{{#ifeq status pending}} selected{{/ifeq}}>pending</option>\n        <option value="paid"{{#ifeq status paid}} selected{{/ifeq}}>paid</option>\n        <option value="refunded"{{#ifeq status refunded}} selected{{/ifeq}}>refunded</option>\n        <option value="cancelled"{{#ifeq status cancelled}} selected{{/ifeq}}>cancelled</option>\n      </select>\n      <select name="fulfillment_status" style="padding:3px 6px;font-size:0.8rem;">\n        <option value="unfulfilled"{{#ifeq fulfillment_status unfulfilled}} selected{{/ifeq}}>unfulfilled</option>\n        <option value="fulfilled"{{#ifeq fulfillment_status fulfilled}} selected{{/ifeq}}>fulfilled</option>\n        <option value="shipped"{{#ifeq fulfillment_status shipped}} selected{{/ifeq}}>shipped</option>\n      </select>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n        data-method="PUT" data-post="/admin/merch-sales/{{id}}">Save</button>\n    </div>\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No merch orders yet.</p>{{/each}}\n</div>\n\n<div data-tab-pane="donations" style="display:none;">\n  {{#each donations.data}}\n  <div class="commerce-admin-row" style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <div style="display:flex;justify-content:space-between;">\n      <strong style="font-size:0.85rem;">{{amount_label}}</strong>\n      <span style="font-size:0.8rem;opacity:0.8;">{{#if acknowledged}}acknowledged{{else}}new{{/if}}</span>\n    </div>\n    <div style="font-size:0.72rem;opacity:0.65;">\n      {{#if donor_info.name}}{{donor_info.name}}{{else}}Anonymous{{/if}}\n      \xb7 {{payment_method}} \xb7 {{status}}{{#if message}} \u2014 {{message}}{{/if}}\n    </div>\n    {{#if acknowledged}}{{else}}\n    <button type="button" class="trellis-btn trellis-btn-sm" style="margin-top:4px;"\n      data-method="PUT" data-post="/admin/donations/{{id}}"\n      data-body=\'{"acknowledge":true}\'>Acknowledge</button>\n    {{/if}}\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No donations yet.</p>{{/each}}\n</div>\n\n<div data-tab-pane="settings" style="display:none;">\n  <p style="font-size:0.78rem;opacity:0.65;margin:0 0 10px;">\n    Checkout links used for donations and products without their own URL.\n  </p>\n  {{#each settings.data}}\n  <div class="commerce-admin-row" data-form style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <input type="hidden" name="platform" value="{{platform}}">\n    <strong style="font-size:0.85rem;">{{platform}}</strong>\n    <div style="display:flex;gap:6px;margin-top:4px;align-items:center;">\n      <input type="text" name="checkout_url" placeholder="https://\u2026 checkout URL"\n        value="{{config.checkout_url}}"\n        style="flex:1;padding:5px 8px;font-size:0.8rem;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;">\n      <label style="font-size:0.78rem;display:flex;gap:4px;align-items:center;white-space:nowrap;">\n        <input type="checkbox" name="is_active"{{#if is_active}} checked{{/if}}> active\n      </label>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n        data-method="PUT" data-post="/admin/payment-settings">Save</button>\n    </div>\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No payment settings configured.</p>{{/each}}\n</div>\n','{{#if providers}}\n<div style="display:flex;gap:6px;margin-bottom:8px;">\n  <select data-set="cf" data-refresh\n    style="flex:1;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    <option value="">All clients</option>\n    {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}\n  </select>\n</div>\n\n<details style="margin-bottom:10px;">\n  <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ Note</summary>\n  <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n    <select name="client_user_id" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;">\n      <option value="">Select client\u2026</option>\n      {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}\n    </select>\n    <select name="appointment_id" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;">\n      <option value="">No linked appointment</option>\n      {{#each appointments.appointments}}<option value="{{id}}">{{when_label}} \xb7 {{client_name}}</option>{{/each}}\n    </select>\n    <textarea name="body" rows="4" placeholder="Session notes\u2026"\n      style="width:100%;box-sizing:border-box;margin-bottom:6px;padding:6px 8px;font-size:0.85rem;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;"></textarea>\n    <select name="visibility" style="width:100%;margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">\n      <option value="practitioner">Practitioner only</option>\n      <option value="client_summary">Share summary with client</option>\n    </select>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n      data-post="/booking/admin/notes">Save note</button>\n  </div>\n</details>\n{{else}}\n<p style="opacity:0.7;font-size:0.85rem;">No booking provider yet \u2014 finish setup to start taking notes.</p>\n{{/if}}\n\n{{#each notes.notes}}\n<div class="treatment-notes-row" style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n  <div style="display:flex;align-items:center;gap:8px;margin-bottom:4px;">\n    <span style="font-weight:600;font-size:0.85rem;">{{client_name}}</span>\n    <span style="font-size:0.75rem;opacity:0.6;">{{created_label}}</span>\n    <span style="font-size:0.7rem;padding:1px 6px;border-radius:8px;border:1px solid rgba(128,128,128,0.4);opacity:0.8;">\n      {{#ifeq visibility client_summary}}shared{{else}}private{{/ifeq}}\n    </span>\n    <span style="flex:1;"></span>\n    <details style="display:inline-block;">\n      <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">Edit</summary>\n      <div data-form style="margin-top:6px;padding:8px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n        <textarea name="body" rows="4"\n          style="width:100%;box-sizing:border-box;margin-bottom:6px;padding:6px 8px;font-size:0.85rem;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;">{{body}}</textarea>\n        <select name="visibility" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;">\n          <option value="practitioner"{{#ifeq visibility practitioner}} selected{{/ifeq}}>Practitioner only</option>\n          <option value="client_summary"{{#ifeq visibility client_summary}} selected{{/ifeq}}>Share summary with client</option>\n        </select>\n        <select name="appointment_id" style="width:100%;margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">\n          {{#each appointment_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{label}}</option>{{/each}}\n        </select>\n        <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n          data-method="PUT" data-post="/booking/admin/notes/{{id}}">Update note</button>\n      </div>\n    </details>\n    <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n      data-method="DELETE" data-post="/booking/admin/notes/{{id}}"\n      data-confirm="Delete this note?">Delete</button>\n  </div>\n  <div style="font-size:0.85rem;white-space:pre-wrap;">{{body}}</div>\n</div>\n{{else}}\n{{#if providers}}<p style="opacity:0.7;font-size:0.85rem;">No treatment notes yet.</p>{{/if}}\n{{/each}}\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div data-tab-bar style="display:flex;gap:12px;padding:10px 16px;border-bottom:1px solid var(--border,#e9ecef);">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-tab="pages">Pages and Routes</button>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-tab="users">User configuration</button>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-tab="website">Website configuration</button>\n    <span style="flex:1"></span>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-refresh>\u21bb Refresh</button>\n  </div>\n\n  <div data-tab-pane="pages" style="flex:1;overflow:hidden;">\n   <div style="display:flex;height:100%;">\n    {{#if ws.page}}\n    <div style="width:220px;border-right:1px solid var(--border,#e9ecef);overflow-y:auto;padding:12px;">\n      <div style="font-weight:600;margin-bottom:8px;">Pages</div>\n      {{#each ws.pages}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="page={{slug}}" style="display:block;width:100%;text-align:left;margin-bottom:4px;{{#ifeq selected true}}font-weight:700;{{/ifeq}}">{{title}}</button>\n      {{/each}}\n    </div>\n    <div style="flex:1;overflow-y:auto;padding:16px;">\n      <h3 style="margin:0 0 12px 0;">Active Layout: {{ws.route}}</h3>\n      <div style="display:flex;flex-direction:column;gap:8px;margin-bottom:16px;">\n        {{#each ws.sections}}\n        <div style="display:flex;justify-content:space-between;align-items:center;border:1px solid rgba(128,128,128,0.2);border-radius:6px;padding:10px 12px;">\n          <div>\n            <strong>\ud83e\udde9 {{type}}</strong>\n            <small style="color:#64748b;display:block;">ID: {{id}}{{#if preview}} \u2014 {{preview}}{{/if}}</small>\n          </div>\n          <div style="display:flex;gap:6px;align-items:center;">\n            {{#if editor}}\n            <details style="position:relative;">\n              <summary style="cursor:pointer;font-size:0.75rem;opacity:0.8;list-style:none;">\u270f\ufe0f Edit content</summary>\n              <div style="position:absolute;right:0;top:100%;z-index:6;background:var(--trellis-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:12px;width:340px;max-height:60vh;overflow-y:auto;">\n                <div style="font-size:0.78rem;font-weight:600;margin-bottom:8px;">Edit content \u2014 {{editor.type}}</div>\n                <form data-form style="display:flex;flex-direction:column;gap:8px;">\n                  {{#ifeq editor.method POST}}\n                  <input type="hidden" name="page_slug" value="{{ws.page}}">\n                  <input type="hidden" name="section_id" value="{{id}}">\n                  <input type="hidden" name="type" value="{{type}}">\n                  <input type="hidden" name="status" value="published">\n                  <input type="hidden" name="share_scope" value="public">\n                  {{/ifeq}}\n                  {{#each editor.fields}}\n                  {{#ifeq input textarea}}\n                  <label style="font-size:0.72rem;">{{label}}<textarea name="{{key}}" rows="3" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.78rem;">{{value}}</textarea></label>\n                  {{else}}\n                  {{#ifeq input checkbox}}\n                  <label style="font-size:0.72rem;display:flex;gap:6px;align-items:center;"><input type="checkbox" name="{{key}}" {{#ifeq value 1}}checked{{/ifeq}}> {{label}}</label>\n                  {{else}}\n                  <label style="font-size:0.72rem;">{{label}}<input type="{{input}}" name="{{key}}" value="{{value}}" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.78rem;"></label>\n                  {{/ifeq}}\n                  {{/ifeq}}\n                  {{/each}}\n                  <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="{{editor.save_url}}" data-method="{{editor.method}}">Save content</button>\n                </form>\n              </div>\n            </details>\n            {{/if}}\n            <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/pages/{{ws.page}}/sections/{{id}}" data-confirm="Delete this section?">\u274c</button>\n          </div>\n        </div>\n        {{/each}}\n      </div>\n      <div data-drop-post="/admin/page-workspace/sections" data-drop-body=\'{"page":"{{page}}"}\' style="border:2px dashed var(--accent,#2b9348);border-radius:6px;padding:24px;text-align:center;">\n        <strong>(+) Drag element from palette here</strong> to append to page mapping.\n      </div>\n    </div>\n    <div style="width:260px;border-left:1px solid var(--border,#e9ecef);overflow-y:auto;padding:12px;">\n      <div style="font-weight:600;margin-bottom:8px;">Component Palette</div>\n      {{#each palette.components}}\n      <div draggable="true" data-drag-type="{{type}}" style="padding:10px;margin-bottom:8px;border:1px solid rgba(128,128,128,0.2);border-radius:6px;cursor:grab;">\n        <strong style="display:block;font-size:0.8rem;">{{label}}</strong>\n        <small style="color:#64748b;">{{desc}}</small>\n      </div>\n      {{/each}}\n    </div>\n    {{else}}\n    <div style="padding:24px;opacity:0.6;">Loading workspace\u2026</div>\n    {{/if}}\n   </div>\n  </div>\n\n  <div data-tab-pane="users" style="flex:1;overflow-y:auto;padding:16px;display:none;">\n    <h3 style="margin:0 0 12px 0;">\ud83d\udc65 User organization</h3>\n    <div style="font-size:0.8rem;opacity:0.7;margin-bottom:12px;">Organize users into departments, teams, and design groups.</div>\n\n    <details style="margin-bottom:14px;">\n      <summary style="cursor:pointer;font-size:0.82rem;opacity:0.85;">+ New organization unit</summary>\n      <form data-form style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-top:8px;">\n        <input name="name" type="text" placeholder="Name" style="padding:5px 8px;font-size:0.8rem;">\n        <select name="type" style="padding:5px 8px;font-size:0.8rem;">\n          <option value="department">department</option>\n          <option value="team">team</option>\n          <option value="group">group</option>\n        </select>\n        <input name="description" type="text" placeholder="Description (optional)" style="padding:5px 8px;font-size:0.8rem;">\n        <select name="parent_id" style="padding:5px 8px;font-size:0.8rem;">\n          <option value="">No parent</option>\n          {{#each orgs.organization_units}}<option value="{{id}}">{{name}}</option>{{/each}}\n        </select>\n        <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/organization-units">Create</button>\n      </form>\n    </details>\n\n    {{#each orgs.organization_units}}\n    <div style="border:1px solid rgba(128,128,128,0.2);border-radius:6px;padding:12px;margin-bottom:10px;">\n      <div style="display:flex;justify-content:space-between;align-items:center;">\n        <div>\n          <strong>{{name}}</strong>\n          <small style="color:#64748b;display:block;">{{type}} \xb7 {{members_count}} member(s){{#if parent_name}} \xb7 under {{parent_name}}{{/if}}</small>\n        </div>\n        <div style="display:flex;gap:6px;">\n          <details style="position:relative;">\n            <summary style="cursor:pointer;font-size:0.75rem;opacity:0.8;list-style:none;">Members</summary>\n            <div style="position:absolute;right:0;top:100%;z-index:6;background:var(--trellis-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:12px;width:360px;">\n              <div style="font-size:0.78rem;font-weight:600;margin-bottom:8px;">Members</div>\n              {{#each member_rows}}\n              <div style="display:flex;justify-content:space-between;align-items:center;padding:4px 0;font-size:0.78rem;">\n                <span>{{name}} <small style="opacity:0.6;">{{email}}{{#if title}} \xb7 {{title}}{{/if}}</small></span>\n                <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="{{remove_url}}" data-confirm="Remove this member?">\u2715</button>\n              </div>\n              {{else}}\n              <div style="font-size:0.75rem;opacity:0.6;">No members yet.</div>\n              {{/each}}\n              <form data-form style="display:flex;gap:6px;align-items:center;margin-top:8px;">\n                <select name="user_id" style="flex:1;font-size:0.75rem;padding:4px 6px;">\n                  {{#each member_options}}<option value="{{value}}">{{label}}</option>{{/each}}\n                </select>\n                <input name="title" type="text" placeholder="Title" style="width:90px;font-size:0.75rem;padding:4px 6px;">\n                <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/organization-units/{{id}}/members">Add</button>\n              </form>\n            </div>\n          </details>\n          <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/organization-units/{{id}}" data-confirm="Delete this organization unit?">\ud83d\uddd1</button>\n        </div>\n      </div>\n    </div>\n    {{else}}\n    <div style="font-size:0.8rem;opacity:0.6;">No organization units yet.</div>\n    {{/each}}\n  </div>\n\n  <div data-tab-pane="website" style="flex:1;overflow-y:auto;padding:16px;display:none;">\n    <h3 style="margin:0 0 16px 0;">\u2699\ufe0f General settings</h3>\n    <form data-form style="display:flex;flex-direction:column;gap:10px;max-width:560px;margin-bottom:24px;">\n      <label style="font-size:0.78rem;font-weight:600;">Site title<input name="site_title" type="text" value="{{site.site.title}}" style="width:100%;margin-top:3px;padding:6px 8px;font-size:0.82rem;"></label>\n      <label style="font-size:0.78rem;font-weight:600;">Site description<textarea name="site_description" rows="3" style="width:100%;margin-top:3px;padding:6px 8px;font-size:0.82rem;">{{site.site.description}}</textarea></label>\n      <label style="font-size:0.78rem;font-weight:600;">Theme<input name="site_theme" type="text" value="{{site.site.theme}}" style="width:100%;margin-top:3px;padding:6px 8px;font-size:0.82rem;"></label>\n      <div><button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/site-config" data-method="PUT">\ud83d\udcbe Save general settings</button></div>\n    </form>\n\n    <h3 style="margin:0 0 8px 0;padding-top:16px;border-top:1px solid var(--border,#e9ecef);">\ud83c\udfa8 Theme &amp; design tokens</h3>\n    <div style="font-size:0.75rem;opacity:0.6;margin-bottom:8px;">category.key inputs \u2014 saved together.</div>\n    <form data-form style="display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:8px;margin-bottom:12px;">\n      {{#each tokens.token_rows}}\n      <label style="font-size:0.72rem;">{{category}}.{{key}}<input type="text" name="{{dot_key}}" value="{{value}}" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.78rem;"></label>\n      {{/each}}\n      <div style="grid-column:1/-1;"><button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/design-tokens" data-method="PUT">\ud83d\udcbe Save design tokens</button></div>\n    </form>\n  </div>\n</div>\n\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;overflow-y:auto;">\n  {{#if grid.week_label}}\n  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:6px;">\n    <span class="trellis-widget-title">Availability</span>\n    <div style="display:flex;align-items:center;gap:6px;">\n      <select name="provider_id" data-set="pid" data-refresh style="font-size:0.8rem;padding:2px 4px;">\n        {{#each providers}}\n        <option value="{{id}}">{{name}}</option>\n        {{/each}}\n      </select>\n      <span style="font-size:0.8rem;font-weight:600;">{{grid.week_label}}</span>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-refresh>\u21bb</button>\n    </div>\n  </div>\n\n  <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-bottom:6px;">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-var="tool=open">+ Hours</button>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-var="tool=off">Block</button>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-var="tool=vacation">Vacation</button>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-var="tool=">Clear</button>\n    <span style="font-size:0.72rem;opacity:0.6;">pick a tool, then drag across a day (vacation: click a day)</span>\n  </div>\n\n  <div data-paint-post="/booking/admin/blocks" style="display:flex;gap:4px;margin-bottom:10px;">\n    {{#each grid.days}}\n    <div style="flex:1;min-width:0;">\n      <div style="text-align:center;font-size:0.7rem;font-weight:600;padding:2px 0;{{#ifeq is_today true}}background:rgba(90,140,90,0.25);border-radius:4px;{{/ifeq}}">{{dow_label}}</div>\n      <div style="position:relative;height:704px;border:1px solid rgba(128,128,128,0.15);border-radius:4px;overflow:hidden;">\n        {{#each cells}}\n        <div data-paint data-day="{{day}}" data-min="{{min}}" data-date="{{date}}" style="height:22px;border-bottom:1px solid rgba(128,128,128,0.07);"></div>\n        {{/each}}\n        {{#each bars}}\n        <div class="{{bar_class}}" style="position:absolute;left:2px;right:2px;{{style}}{{#ifeq bar_class avail-off}}background:rgba(200,80,80,0.35);{{else}}background:rgba(90,160,90,0.3);{{/ifeq}}border-radius:3px;font-size:0.62rem;padding:1px 3px;overflow:hidden;white-space:nowrap;{{#ifeq inactive true}}opacity:0.45;{{/ifeq}}">{{text}}</div>\n        {{/each}}\n      </div>\n    </div>\n    {{/each}}\n  </div>\n\n  <div class="trellis-widget-title" style="margin-bottom:4px;">Weekly hours</div>\n  {{#if grid.weekly_blocks}}\n  <div style="display:flex;flex-direction:column;gap:4px;margin-bottom:8px;">\n    {{#each grid.weekly_blocks}}\n    <div style="display:flex;align-items:center;gap:8px;padding:4px 6px;border:1px solid rgba(128,128,128,0.15);border-radius:4px;font-size:0.78rem;">\n      <span style="font-weight:600;min-width:56px;">{{when_label}}</span>\n      <span style="opacity:0.75;">{{time_label}}</span>\n      <span style="{{#ifeq kind_label Blocked}}color:#c87878;{{else}}color:#5aa05a;{{/ifeq}}font-weight:600;">{{kind_label}}</span>\n      <span style="opacity:0.6;flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{skills_label}}</span>\n      <span style="opacity:{{#ifeq active true}}1{{else}}0.4{{/ifeq}};">{{#ifeq active true}}active{{else}}inactive{{/ifeq}}</span>\n      {{#ifeq active true}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body=\'{"active":0}\'>Deactivate</button>\n      {{else}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body=\'{"active":1}\'>Activate</button>\n      {{/ifeq}}\n      <details style="position:relative;">\n        <summary style="cursor:pointer;font-size:0.72rem;opacity:0.7;list-style:none;">edit</summary>\n        <form data-form style="position:absolute;right:0;top:100%;z-index:5;background:var(--trellis-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:8px;display:flex;gap:6px;align-items:center;width:280px;">\n          <input name="service_ids" type="text" value="{{service_ids_csv}}" placeholder="service ids, comma-separated (empty = all)" style="flex:1;font-size:0.72rem;padding:4px 6px;">\n          <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="{{edit_url}}" data-method="PUT">Save</button>\n        </form>\n      </details>\n      <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="{{delete_url}}" data-confirm="Delete this availability block?">\u2715</button>\n    </div>\n    {{/each}}\n  </div>\n  {{else}}\n  <div style="font-size:0.75rem;opacity:0.6;margin-bottom:8px;">No recurring hours set \u2014 clients see no open slots.</div>\n  {{/if}}\n\n  <details style="margin-bottom:10px;">\n    <summary style="cursor:pointer;font-size:0.78rem;opacity:0.8;">+ Add weekly hours</summary>\n    <form data-form style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-top:6px;">\n      <input type="hidden" name="provider_id" value="{{grid.provider_id}}">\n      <input type="hidden" name="schedule_type" value="weekly">\n      <select name="kind" style="font-size:0.78rem;padding:3px 6px;">\n        {{#each grid.kinds}}<option value="{{value}}">{{label}}</option>{{/each}}\n      </select>\n      <select name="weekday" style="font-size:0.78rem;padding:3px 6px;">\n        {{#each grid.weekdays}}<option value="{{value}}"{{#ifeq selected true}} selected{{/ifeq}}>{{label}}</option>{{/each}}\n      </select>\n      <input name="start" type="time" value="09:00" style="font-size:0.78rem;padding:3px 6px;">\n      <input name="end" type="time" value="17:00" style="font-size:0.78rem;padding:3px 6px;">\n      <select name="service_id" style="font-size:0.78rem;padding:3px 6px;">\n        <option value="">All services</option>\n        {{#each grid.services}}<option value="{{id}}">{{label}}</option>{{/each}}\n      </select>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/booking/admin/blocks">Add</button>\n    </form>\n  </details>\n\n  <div class="trellis-widget-title" style="margin-bottom:4px;">Date overrides</div>\n  {{#if grid.date_blocks}}\n  <div style="display:flex;flex-direction:column;gap:4px;">\n    {{#each grid.date_blocks}}\n    <div style="display:flex;align-items:center;gap:8px;padding:4px 6px;border:1px solid rgba(128,128,128,0.15);border-radius:4px;font-size:0.78rem;">\n      <span style="font-weight:600;min-width:86px;">{{when_label}}</span>\n      <span style="opacity:0.75;">{{time_label}}</span>\n      <span style="{{#ifeq kind_label Blocked}}color:#c87878;{{else}}color:#5aa05a;{{/ifeq}}font-weight:600;">{{kind_label}}</span>\n      <span style="opacity:0.6;flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{skills_label}}</span>\n      <span style="opacity:{{#ifeq active true}}1{{else}}0.4{{/ifeq}};">{{#ifeq active true}}active{{else}}inactive{{/ifeq}}</span>\n      {{#ifeq active true}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body=\'{"active":0}\'>Deactivate</button>\n      {{else}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body=\'{"active":1}\'>Activate</button>\n      {{/ifeq}}\n      <details style="position:relative;">\n        <summary style="cursor:pointer;font-size:0.72rem;opacity:0.7;list-style:none;">edit</summary>\n        <form data-form style="position:absolute;right:0;top:100%;z-index:5;background:var(--trellis-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:8px;display:flex;gap:6px;align-items:center;width:280px;">\n          <input name="service_ids" type="text" value="{{service_ids_csv}}" placeholder="service ids, comma-separated (empty = all)" style="flex:1;font-size:0.72rem;padding:4px 6px;">\n          <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="{{edit_url}}" data-method="PUT">Save</button>\n        </form>\n      </details>\n      <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="{{delete_url}}" data-confirm="Delete this availability block?">\u2715</button>\n    </div>\n    {{/each}}\n  </div>\n  {{else}}\n  <div style="font-size:0.75rem;opacity:0.6;">No date overrides yet \u2014 drag on the grid above to create them.</div>\n  {{/if}}\n  {{/if}}\n</div>\n\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  {{#if schedule.schedule.view}}\n  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">\n    <div style="display:flex;gap:4px;">\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="view=month" style="opacity:{{#ifeq schedule.schedule.view month}}1{{else}}0.55{{/ifeq}};font-weight:{{#ifeq schedule.schedule.view month}}700{{else}}400{{/ifeq}};">Month</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="view=week" style="opacity:{{#ifeq schedule.schedule.view week}}1{{else}}0.55{{/ifeq}};font-weight:{{#ifeq schedule.schedule.view week}}700{{else}}400{{/ifeq}};">Week</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="view=day" style="opacity:{{#ifeq schedule.schedule.view day}}1{{else}}0.55{{/ifeq}};font-weight:{{#ifeq schedule.schedule.view day}}700{{else}}400{{/ifeq}};">Day</button>\n    </div>\n    <div style="display:flex;align-items:center;gap:6px;">\n      <select name="provider_id" data-set="pid" data-refresh style="font-size:0.8rem;padding:2px 4px;">\n        {{#each providers}}\n        <option value="{{id}}">{{name}}</option>\n        {{/each}}\n      </select>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="cursor={{schedule.schedule.prev_cursor}}">\u2039</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="cursor={{schedule.schedule.today_cursor}};day={{schedule.schedule.today_day}}">Today</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="cursor={{schedule.schedule.next_cursor}}">\u203a</button>\n      <span class="trellis-widget-title" style="margin-left:8px;">{{schedule.schedule.period_label}}</span>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-refresh>\u21bb</button>\n    </div>\n  </div>\n\n  {{#ifeq schedule.schedule.view month}}\n  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;margin-bottom:4px;">\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Su</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Mo</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Tu</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">We</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Th</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Fr</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Sa</div>\n  </div>\n  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;">\n    {{#each schedule.schedule.cells}}\n    {{#if blank}}<div></div>{{else}}\n    <button type="button" data-var="{{#ifeq is_selected true}}day={{else}}day={{date}}{{/ifeq}}" style="{{cell_style}}">\n      <span style="{{num_style}}">{{day_num}}</span>\n      {{#if count}}<span style="font-size:0.62rem;background:rgba(90,140,90,0.7);color:#fff;border-radius:8px;padding:0 5px;margin-top:2px;">{{count}}</span>{{/if}}\n    </button>\n    {{/if}}\n    {{/each}}\n  </div>\n  {{/ifeq}}\n\n  {{#ifeq schedule.schedule.view week}}\n  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;">\n    {{#each schedule.schedule.days}}\n    <button type="button" data-var="{{#ifeq is_selected true}}day={{else}}day={{date}}{{/ifeq}}" style="{{header_style}}">\n      <span style="font-size:0.62rem;opacity:0.6;">{{weekday_label}}</span>\n      <span style="{{num_style}}">{{day_num}}</span>\n    </button>\n    {{/each}}\n  </div>\n  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;">\n    {{#each schedule.schedule.days}}\n    <div style="position:relative;height:{{cell_height_px}}px;border-left:1px solid rgba(128,128,128,0.15);">\n      {{#each bars}}\n      <button type="button" data-var="day={{date}}" title="{{bar_title}}" style="{{bar_style}}">{{bar_label}}</button>\n      {{/each}}\n    </div>\n    {{/each}}\n  </div>\n  {{/ifeq}}\n\n  {{#ifeq schedule.schedule.view day}}\n  {{#if schedule.schedule.day_detail}}\n  <div style="margin-top:4px;border-top:1px solid rgba(128,128,128,0.25);padding-top:8px;">\n    <div style="font-weight:600;font-size:0.85rem;margin-bottom:6px;">{{schedule.schedule.day_detail.title}}</div>\n    {{#each schedule.schedule.day_detail.appointments}}\n    <div style="display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n      <div style="min-width:52px;font-size:0.8rem;">{{time_label}}</div>\n      <div style="flex:1;font-size:0.8rem;">{{client_name}} \xb7 {{service_name}} ({{status}}{{#ifeq intake_label intake pending}} \xb7 intake pending{{/ifeq}})</div>\n      {{#ifeq status booked}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"confirmed"}\'>Confirm</button>\n      {{/ifeq}}\n      {{#ifeq status confirmed}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"completed"}\'>Done</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"no_show"}\'>No-show</button>\n      {{/ifeq}}\n      {{#ifeq status booked}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"cancelled"}\'>Cancel</button>\n      {{/ifeq}}\n      {{#ifeq status confirmed}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"cancelled"}\'>Cancel</button>\n      {{/ifeq}}\n    </div>\n    {{else}}\n    <p style="padding:8px 0;opacity:0.7;font-size:0.85rem;">No appointments this day.</p>\n    {{/each}}\n  </div>\n  {{/if}}\n  {{/ifeq}}\n\n  {{#if schedule.schedule.selected}}\n  <div style="margin-top:12px;border-top:1px solid rgba(128,128,128,0.25);padding-top:8px;">\n    <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:6px;">\n      <div style="font-weight:600;font-size:0.85rem;">{{schedule.schedule.selected.title}}</div>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="day=">\u2715</button>\n    </div>\n    {{#each schedule.schedule.selected.appointments}}\n    <div style="display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n      <div style="min-width:52px;font-size:0.8rem;">{{time_label}}</div>\n      <div style="flex:1;font-size:0.8rem;">{{client_name}} \xb7 {{service_name}} ({{status}}{{#ifeq intake_label intake pending}} \xb7 intake pending{{/ifeq}})</div>\n      {{#ifeq status booked}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"confirmed"}\'>Confirm</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"completed"}\'>Done</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"no_show"}\'>No-show</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"cancelled"}\'>Cancel</button>\n      {{/ifeq}}\n      {{#ifeq status confirmed}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"completed"}\'>Done</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"no_show"}\'>No-show</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"cancelled"}\'>Cancel</button>\n      {{/ifeq}}\n    </div>\n    {{else}}\n    <p style="padding:8px 0;opacity:0.7;font-size:0.85rem;">No appointments this day.</p>\n    {{/each}}\n  </div>\n  {{/if}}\n  {{else}}\n  <p style="padding:8px 0;opacity:0.7;">No booking provider yet \u2014 finish setup to see the calendar.</p>\n  {{/if}}\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">\n    <span class="trellis-widget-title">Timeline</span>\n    <div style="display:flex;gap:6px;">\n      <button type="button" class="trellis-btn trellis-btn-sm" data-refresh>\u21bb</button>\n    </div>\n  </div>\n\n  <details style="margin-bottom:8px;">\n    <summary style="cursor:pointer;font-size:0.8rem;opacity:0.8;">New timeline entry</summary>\n    <form data-form style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:8px;">\n      <input type="hidden" name="status" value="published">\n      <label style="font-size:0.75rem;">Title *<input name="title" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Company / project<input name="company_or_project" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Role<input name="role" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Era<input name="era" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Tagline<input name="tagline" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Tech stack (comma-separated)<input name="tech_stack" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Start date (YYYY-MM-DD)<input name="start_date" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">End date (YYYY-MM-DD)<input name="end_date" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <div style="grid-column:1/-1;">\n        <label style="font-size:0.75rem;">Description<textarea name="description" rows="3" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></textarea></label>\n      </div>\n      <div style="grid-column:1/-1;">\n        <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/timeline-entries">Create entry</button>\n      </div>\n    </form>\n  </details>\n\n  {{#each entries.data}}\n  <div style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n    <div style="display:flex;align-items:baseline;gap:8px;">\n      <strong style="font-size:0.9rem;">{{title}}</strong>\n      <span style="font-size:0.78rem;opacity:0.65;">{{era_label}}</span>\n    </div>\n    <div style="font-size:0.8rem;opacity:0.75;margin:2px 0 6px;">{{meta_label}}</div>\n    <div style="display:flex;gap:6px;flex-wrap:wrap;">\n      {{#ifeq status published}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body=\'{"status":"draft"}\'>Unpublish</button>\n      {{else}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body=\'{"status":"published"}\'>Publish</button>\n      {{/ifeq}}\n      {{#ifeq featured true}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body=\'{"featured":false}\'>Unfeature</button>\n      {{else}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body=\'{"featured":true}\'>Feature</button>\n      {{/ifeq}}\n      <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/timeline-entries/{{id}}" data-confirm="Delete this timeline entry?">Delete</button>\n    </div>\n  </div>\n  {{else}}\n  <p style="padding:8px 0;opacity:0.7;">No timeline entries yet.</p>\n  {{/each}}\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;">\n  <div style="display:flex;gap:8px;align-items:center;margin-bottom:6px;">\n    <span style="font-size:0.8rem;">Level:</span>\n    <select name="level" data-set="level" data-refresh style="font-size:0.8rem;padding:2px 4px;">\n      <option value="">All levels</option>\n      <option value="ERROR">Error</option>\n      <option value="WARNING">Warning</option>\n      <option value="INFO">Info</option>\n      <option value="DEBUG">Debug</option>\n    </select>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-refresh style="margin-left:auto;">\u21bb</button>\n    <span style="font-size:0.75rem;opacity:0.6;">{{logs.total}} entries</span>\n  </div>\n  <div style="flex:1;overflow-y:auto;font-family:monospace;font-size:0.78rem;line-height:1.4;white-space:pre-wrap;color:inherit;">\n    {{#each logs.logs}}\n    <div>{{line}}</div>\n    {{else}}\n    <div style="opacity:0.6;font-family:sans-serif;">No log entries.</div>\n    {{/each}}\n  </div>\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">\n    <span class="trellis-widget-title">\ud83c\udf10 Traffic Analytics</span>\n    <select name="days" data-set="days" data-refresh style="font-size:0.8rem;padding:2px 4px;">\n      <option value="7">Last 7 days</option>\n      <option value="30">Last 30 days</option>\n      <option value="90">Last 90 days</option>\n    </select>\n  </div>\n\n  <div data-tab="overview" class="trellis-btn trellis-btn-sm tab-button active" style="align-self:flex-start;margin-bottom:6px;">Overview</div>\n  <div data-tab="pages" class="trellis-btn trellis-btn-sm tab-button" style="align-self:flex-start;margin-bottom:6px;">Top Pages</div>\n  <div data-tab="referrers" class="trellis-btn trellis-btn-sm tab-button" style="align-self:flex-start;margin-bottom:6px;">Referrers</div>\n\n  <div data-tab-pane="overview" style="flex:1;overflow-y:auto;">\n    <div style="display:flex;gap:16px;margin-bottom:16px;flex-wrap:wrap;">\n      <div style="flex:1;min-width:120px;padding:12px;border:1px solid rgba(74,246,38,0.3);border-radius:4px;">\n        <div style="font-size:1.5rem;font-weight:bold;">{{summary.pageviews}}</div>\n        <div style="font-size:0.8rem;opacity:0.7;">Pageviews</div>\n      </div>\n      <div style="flex:1;min-width:120px;padding:12px;border:1px solid rgba(74,246,38,0.3);border-radius:4px;">\n        <div style="font-size:1.5rem;font-weight:bold;">{{summary.unique_sessions}}</div>\n        <div style="font-size:0.8rem;opacity:0.7;">Unique sessions</div>\n      </div>\n    </div>\n    {{#if summary.top_pages}}\n    <table class="data-table" style="width:100%;font-size:0.85rem;">\n      <thead><tr><th style="text-align:left;padding:4px 8px;">Page</th><th style="text-align:left;padding:4px 8px;">Views</th></tr></thead>\n      <tbody>\n      {{#each summary.top_pages}}\n      <tr><td style="padding:4px 8px;">{{page_slug}}</td><td style="padding:4px 8px;">{{views}}</td></tr>\n      {{/each}}\n      </tbody>\n    </table>\n    {{else}}\n    <p style="opacity:0.7;">No pageviews recorded in this window yet.</p>\n    {{/if}}\n  </div>\n\n  <div data-tab-pane="pages" style="flex:1;overflow-y:auto;display:none;">\n    {{#if pages.pages}}\n    <table class="data-table" style="width:100%;font-size:0.85rem;">\n      <thead><tr><th style="text-align:left;padding:4px 8px;">Page</th><th style="text-align:left;padding:4px 8px;">Views</th></tr></thead>\n      <tbody>\n      {{#each pages.pages}}\n      <tr><td style="padding:4px 8px;">{{page_slug}}</td><td style="padding:4px 8px;">{{views}}</td></tr>\n      {{/each}}\n      </tbody>\n    </table>\n    {{else}}\n    <p style="opacity:0.7;">No page data in this window.</p>\n    {{/if}}\n  </div>\n\n  <div data-tab-pane="referrers" style="flex:1;overflow-y:auto;display:none;">\n    {{#if referrers.referrers}}\n    <table class="data-table" style="width:100%;font-size:0.85rem;">\n      <thead><tr><th style="text-align:left;padding:4px 8px;">Referrer</th><th style="text-align:left;padding:4px 8px;">Count</th></tr></thead>\n      <tbody>\n      {{#each referrers.referrers}}\n      <tr><td style="padding:4px 8px;">{{#if referrer}}{{referrer}}{{else}}(direct){{/if}}</td><td style="padding:4px 8px;">{{count}}</td></tr>\n      {{/each}}\n      </tbody>\n    </table>\n    {{else}}\n    <p style="opacity:0.7;">No referrer data in this window.</p>\n    {{/if}}\n  </div>\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">\n    <span class="trellis-widget-title">/{{page}} sections</span>\n    <div style="display:flex;gap:6px;">\n      <button type="button" class="trellis-btn trellis-btn-sm" data-refresh>\u21bb</button>\n    </div>\n  </div>\n\n  <details style="margin-bottom:8px;">\n    <summary style="cursor:pointer;font-size:0.8rem;opacity:0.8;">+ Section</summary>\n    <form data-form style="margin-top:8px;">\n      <input name="id" type="text" placeholder="section-id (slug)" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;box-sizing:border-box;">\n      <div class="opa-rich-editor" data-rich-editor style="margin-bottom:6px;">\n        <div class="opa-rich-toolbar">\n          <button type="button" data-cmd="bold" title="Bold"><b>B</b></button>\n          <button type="button" data-cmd="italic" title="Italic"><i>I</i></button>\n          <button type="button" data-cmd="underline" title="Underline"><u>U</u></button>\n          <button type="button" data-cmd="formatBlock" data-value="h2" title="Heading">H2</button>\n          <button type="button" data-cmd="insertUnorderedList" title="List">\u2022\u2261</button>\n          <button type="button" data-cmd="formatBlock" data-value="blockquote" title="Quote">\u275d</button>\n          <button type="button" data-cmd="createLink" title="Link">\ud83d\udd17</button>\n        </div>\n        <div class="opa-rich-body" contenteditable="true" style="min-height:140px"></div>\n        <input type="hidden" name="html" value="">\n      </div>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/pages/{{page}}/sections">Add</button>\n    </form>\n  </details>\n\n  {{#each sections}}\n  <div style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <div style="display:flex;align-items:center;gap:8px;margin-bottom:4px;">\n      <span style="font-weight:600;font-size:0.8rem;opacity:0.8;">{{id}}</span>\n      <span style="flex:1;"></span>\n      <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/pages/{{page}}/sections/{{id}}" data-confirm="Delete section \'{{id}}\'?">Delete</button>\n    </div>\n    <div style="font-size:0.78rem;opacity:0.6;margin-bottom:4px;">{{preview}}</div>\n    <details>\n      <summary style="cursor:pointer;font-size:0.78rem;opacity:0.7;">Edit</summary>\n      <form data-form style="margin-top:6px;">\n        <div class="opa-rich-editor" data-rich-editor style="margin-bottom:6px;">\n          <div class="opa-rich-toolbar">\n            <button type="button" data-cmd="bold" title="Bold"><b>B</b></button>\n            <button type="button" data-cmd="italic" title="Italic"><i>I</i></button>\n            <button type="button" data-cmd="underline" title="Underline"><u>U</u></button>\n            <button type="button" data-cmd="formatBlock" data-value="h2" title="Heading">H2</button>\n            <button type="button" data-cmd="insertUnorderedList" title="List">\u2022\u2261</button>\n            <button type="button" data-cmd="formatBlock" data-value="blockquote" title="Quote">\u275d</button>\n            <button type="button" data-cmd="createLink" title="Link">\ud83d\udd17</button>\n          </div>\n          <div class="opa-rich-body" contenteditable="true" style="min-height:180px">{{{content.html}}}</div>\n          <input type="hidden" name="html" value="">\n        </div>\n        <div style="display:flex;gap:6px;margin-top:6px;">\n          <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-method="PUT" data-post="/admin/pages/{{page}}/sections/{{id}}">Save</button>\n        </div>\n      </form>\n    </details>\n  </div>\n  {{else}}\n  <p style="padding:12px 0;opacity:0.7;font-size:0.85rem;">No editable sections on this page.</p>\n  {{/each}}\n</div>\n','<div data-detail-scope style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div class="trellis-widget-header"><span>\ud83e\udd1d REPUTATION &amp; TRUST</span></div>\n  <div style="display:flex;gap:4px;padding:8px 16px 0;">\n    <button type="button" class="tab-button active" data-tab="rep">My Reputation</button>\n    <button type="button" class="tab-button" data-tab="rels">Trust Relationships</button>\n    <button type="button" class="tab-button" data-tab="mesh">Mesh Trust</button>\n    <button type="button" class="tab-button" data-tab="establish">Establish Trust</button>\n  </div>\n  <div style="flex:1;overflow-y:auto;padding:16px;">\n\n    <div data-tab-pane="rep">\n      <div style="display:flex;gap:16px;margin-bottom:16px;flex-wrap:wrap;">\n        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">\n          <div style="font-size:1.6rem;font-weight:bold;">{{rep.reputation_score}}</div>\n          <div class="content-item-meta">Reputation</div>\n        </div>\n        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">\n          <div style="font-size:1.6rem;font-weight:bold;">{{rep.access_level}}</div>\n          <div class="content-item-meta">Access Tier</div>\n        </div>\n        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">\n          <div style="font-size:1.6rem;font-weight:bold;">{{#ifeq rep.can_access_p2p true}}Yes{{else}}No{{/ifeq}}</div>\n          <div class="content-item-meta">P2P Access</div>\n        </div>\n        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">\n          <div style="font-size:1.6rem;font-weight:bold;">{{rep.activity_status}}</div>\n          <div class="content-item-meta">Activity</div>\n        </div>\n      </div>\n\n      <table class="data-table" style="margin-bottom:12px;">\n        {{#each rep.stats_rows}}<tr><td>{{label}}</td><td>{{value}}</td></tr>{{/each}}\n      </table>\n\n      <button type="button" class="trellis-btn trellis-btn-sm" data-detail="/reputation/token">Generate reputation token</button>\n      <div data-detail-out style="margin-top:10px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;display:none;"></div>\n\n      <h4 style="margin-top:20px;">Recent history</h4>\n      <table class="data-table">\n        <tr><th>When</th><th>Change</th><th>Reason</th><th>New score</th></tr>\n        {{#each hist.data}}\n        <tr><td>{{created_at}}</td><td>{{score_change}}</td><td>{{reason}}</td><td>{{new_score}}</td></tr>\n        {{else}}\n        <tr><td colspan="4" class="content-item-meta">No history yet.</td></tr>\n        {{/each}}\n      </table>\n    </div>\n\n    <div data-tab-pane="rels" style="display:none;">\n      <table class="data-table">\n        <tr><th>Peer</th><th>Trust level</th><th>Established</th><th></th></tr>\n        {{#each rels.data}}\n        <tr>\n          <td>{{peer_name}}</td>\n          <td>{{trust_label}}</td>\n          <td>{{established_at}}</td>\n          <td><button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/trust/{{id}}" data-confirm="Revoke this trust relationship?">Revoke</button></td>\n        </tr>\n        {{else}}\n        <tr><td colspan="4" class="content-item-meta">No trust relationships yet.</td></tr>\n        {{/each}}\n      </table>\n    </div>\n\n    <div data-tab-pane="mesh" style="display:none;">\n      <p class="content-item-meta">{{nodes.trusted_count}} of {{nodes.total}} peer(s) trusted. Trust is automatic once a peer\'s reputation estimation exceeds 5.0; the control plane is trusted by default.</p>\n      <table class="data-table">\n        <tr><th>Peer</th><th>Address</th><th>Estimation</th><th>Trust</th><th>Source</th><th>Trusted peers</th><th>Status</th><th></th></tr>\n        {{#each nodes.nodes}}\n        <tr>\n          <td>{{display_name}}</td>\n          <td>{{address_label}}</td>\n          <td>{{reputation_score}}</td>\n          <td>{{#if display_trust_label}}{{display_trust_label}}{{else}}\u2014{{/if}}</td>\n          <td>{{source_label}}</td>\n          <td>{{trusted_peers_count}}</td>\n          <td>{{status}}</td>\n          <td>\n            {{#if can_toggle}}\n              {{#ifeq trusted true}}\n              <button type="button" class="tab-button" data-method="PUT" data-body=\'{"trusted":false}\' data-post="{{toggle_url}}">Revoke</button>\n              {{else}}\n              <button type="button" class="tab-button" data-method="PUT" data-body=\'{"trusted":true}\' data-post="{{toggle_url}}">Trust</button>\n              {{/ifeq}}\n            {{/if}}\n          </td>\n        </tr>\n        {{/each}}\n      </table>\n    </div>\n\n    <div data-tab-pane="establish" style="display:none;">\n      <p class="content-item-meta">Enter a peer\'s user ID and the reputation token they shared with you. Both parties must have a reputation of at least 10.0.</p>\n      <form data-form style="max-width:520px;display:flex;flex-direction:column;gap:10px;">\n        <label style="font-size:0.8rem;">Peer user ID<input name="peer_id" type="number" class="form-input" placeholder="Peer user ID" style="width:100%;"></label>\n        <label style="font-size:0.8rem;">Peer reputation token<textarea name="peer_reputation_token" class="form-input" rows="3" placeholder="Peer reputation token" style="width:100%;"></textarea></label>\n        <div><button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/trust/establish">Establish trust</button></div>\n      </form>\n    </div>\n\n  </div>\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div style="display:flex;gap:4px;padding:8px 16px 0;flex-wrap:wrap;">\n    <button type="button" class="tab-button active" data-tab="messages">Messages</button>\n    <button type="button" class="tab-button" data-tab="comments">Comments</button>\n    <button type="button" class="tab-button" data-tab="subs">Subscribers</button>\n    <button type="button" class="tab-button" data-tab="fans">Fans</button>\n    <button type="button" class="tab-button" data-tab="groups">Fan groups</button>\n  </div>\n  <div style="flex:1;overflow-y:auto;padding:16px;">\n\n    <div data-tab-pane="messages">\n      <select data-set="mstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">\n        <option value="new">New</option>\n        <option value="read">Read</option>\n        <option value="archived">Archived</option>\n        <option value="">All</option>\n      </select>\n      <p class="messages-count">{{msg.total}} message(s)</p>\n      {{#each msg.data}}\n      <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n        <div style="display:flex;justify-content:space-between;gap:8px;">\n          <strong>{{name}} &lt;{{email}}&gt;</strong>\n          <span>{{subject}}</span>\n        </div>\n        <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>\n        <div style="display:flex;gap:6px;flex-wrap:wrap;">\n          {{#ifeq status new}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"read"}\' data-post="/admin/messages/{{id}}/status">Mark read</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"archived"}\' data-post="/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}\n          {{#ifeq status read}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"new"}\' data-post="/admin/messages/{{id}}/status">Mark new</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"archived"}\' data-post="/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}\n          {{#ifeq status archived}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"new"}\' data-post="/admin/messages/{{id}}/status">Mark new</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"read"}\' data-post="/admin/messages/{{id}}/status">Mark read</button>{{/ifeq}}\n        </div>\n      </div>\n      {{else}}\n      <p class="messages-empty">No messages.</p>\n      {{/each}}\n    </div>\n\n    <div data-tab-pane="comments" style="display:none;">\n      <select data-set="cstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">\n        <option value="pending">Pending</option>\n        <option value="approved">Approved</option>\n        <option value="rejected">Rejected</option>\n        <option value="spam">Spam</option>\n        <option value="">All</option>\n      </select>\n      <p class="messages-count">{{com.total}} comment(s)</p>\n      {{#each com.data}}\n      <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n        <div style="display:flex;justify-content:space-between;gap:8px;">\n          <strong>{{author_name}} on {{collection}}/{{slug}}</strong>\n          <span class="comment-date">{{date_label}}</span>\n        </div>\n        <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>\n        <div style="display:flex;gap:6px;flex-wrap:wrap;">\n          {{#ifeq status approved}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"approved"}\' data-post="/admin/comments/{{id}}/status">Approve</button>{{/ifeq}}\n          {{#ifeq status rejected}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"rejected"}\' data-post="/admin/comments/{{id}}/status">Reject</button>{{/ifeq}}\n          {{#ifeq status spam}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"spam"}\' data-post="/admin/comments/{{id}}/status">Spam</button>{{/ifeq}}\n          <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/comments/{{id}}" data-confirm="Delete this comment?">Delete</button>\n        </div>\n      </div>\n      {{else}}\n      <p class="messages-empty">No comments.</p>\n      {{/each}}\n    </div>\n\n    <div data-tab-pane="subs" style="display:none;">\n      <p class="messages-count">{{subs.subscribers.length}} subscriber(s)</p>\n      {{#each subs.subscribers}}\n      <div style="padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n        <strong>{{email}}</strong>\n        <span> {{name}} \xb7 {{date_label}}</span>\n      </div>\n      {{else}}\n      <p class="messages-empty">No subscribers yet.</p>\n      {{/each}}\n    </div>\n\n    <div data-tab-pane="fans" style="display:none;">\n      <div style="display:flex;gap:6px;padding:4px 0 8px;">\n        <input data-set="fq" data-refresh placeholder="Search fans\u2026" value="" style="flex:1;padding:5px 8px;font-size:0.8rem;">\n      </div>\n      <p class="messages-count">{{fans.data.length}} fan(s)</p>\n      {{#each fans.data}}\n      <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n        <div style="display:flex;justify-content:space-between;gap:8px;">\n          <strong>{{name}} &lt;{{email}}&gt;</strong>\n          <span class="messages-count">{{#ifeq is_subscribed 1}}subscribed{{else}}unsubscribed{{/ifeq}}</span>\n        </div>\n        <p style="margin:6px 0;">{{city}} \xb7 joined {{joined_label}}</p>\n        <div style="display:flex;gap:6px;">\n          {{#ifeq is_subscribed 1}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"is_subscribed":false}\' data-post="/admin/fans/{{id}}">Unsubscribe</button>{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"is_subscribed":true}\' data-post="/admin/fans/{{id}}">Subscribe</button>{{/ifeq}}\n          <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/fans/{{id}}" data-confirm="Delete this fan?">Delete</button>\n        </div>\n      </div>\n      {{else}}\n      <p class="messages-empty">No fans found.</p>\n      {{/each}}\n    </div>\n\n    <div data-tab-pane="groups" style="display:none;">\n      <form data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">\n        <input name="name" placeholder="Group name" required style="flex:2;padding:5px 8px;font-size:0.8rem;">\n        <input name="description" placeholder="Description (optional)" style="flex:3;padding:5px 8px;font-size:0.8rem;">\n        <input name="status" type="hidden" value="active">\n        <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/fan-groups">Create</button>\n      </form>\n      {{#each groups.data}}\n      <div style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n        <div style="display:flex;justify-content:space-between;">\n          <strong>{{name}}</strong>\n          <span class="messages-count">{{member_count}} members</span>\n        </div>\n        <div class="messages-row-meta">{{slug}} \xb7 {{status}} \xb7 {{description}}</div>\n        <div style="display:flex;gap:6px;margin-top:6px;">\n          {{#ifeq status active}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"archived"}\' data-post="/admin/fan-groups/{{id}}">Archive</button>{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"active"}\' data-post="/admin/fan-groups/{{id}}">Activate</button>{{/ifeq}}\n          <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/fan-groups/{{id}}" data-confirm="Delete this fan group?">Delete</button>\n        </div>\n      </div>\n      {{else}}\n      <p class="messages-empty">No fan groups yet.</p>\n      {{/each}}\n    </div>\n\n  </div>\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div style="display:flex;gap:4px;padding:8px 16px 0;flex-wrap:wrap;">\n    <button type="button" class="tab-button active" data-tab="browse">Browse</button>\n    <button type="button" class="tab-button" data-tab="search">Search</button>\n    <button type="button" class="tab-button" data-tab="trending">Trending</button>\n    <button type="button" class="tab-button" data-tab="upload">Upload</button>\n    <button type="button" class="tab-button" data-tab="groups">Groups</button>\n  </div>\n  <div style="flex:1;overflow-y:auto;padding:16px;">\n\n    <div data-tab-pane="browse">\n      <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;">\n        {{#each browse.data}}\n        <div class="content-item">\n          <div class="content-item-title">{{name}}</div>\n          <div class="content-item-meta">{{type}} \xb7 \u2605 {{rating}} \xb7 {{download_count}} downloads</div>\n          {{#if license}}<div class="content-item-meta">License: {{license}}</div>{{/if}}\n          <div class="content-item-meta">{{size_label}} \xb7 {{tags_label}} \xb7 {{created_label}}</div>\n          <div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap;">\n            <button type="button" class="trellis-btn trellis-btn-sm" data-download="/digital-commons/resources/{{id}}/download" data-download-as="{{name}}">\u2b07</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-prompt="Rate 1\u20135:" data-prompt-field="rating" data-post="/digital-commons/resources/{{id}}/rate">\u2605</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-post="/digital-commons/resources/{{id}}/share">\ud83d\udce1</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/digital-commons/resources/{{id}}" data-confirm="Delete &quot;{{name}}&quot;?">\ud83d\uddd1\ufe0f</button>\n          </div>\n        </div>\n        {{else}}\n        <p class="content-item-meta">No resources yet.</p>\n        {{/each}}\n      </div>\n    </div>\n\n    <div data-tab-pane="search" style="display:none;">\n      <div style="display:flex;gap:8px;margin-bottom:12px;flex-wrap:wrap;">\n        <input data-set="sq" data-refresh placeholder="Search\u2026" style="flex:1;min-width:140px;padding:6px 8px;font-size:0.85rem;">\n        <input data-set="stype" data-refresh placeholder="type (image, document\u2026)" style="width:160px;padding:6px 8px;font-size:0.85rem;">\n        <input data-set="stags" data-refresh placeholder="tags (comma-sep)" style="width:160px;padding:6px 8px;font-size:0.85rem;">\n      </div>\n      <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;">\n        {{#each search.results}}\n        <div class="content-item">\n          <div class="content-item-title">{{name}}</div>\n          <div class="content-item-meta">{{type}} \xb7 \u2605 {{rating}} \xb7 {{download_count}} downloads</div>\n          {{#if license}}<div class="content-item-meta">License: {{license}}</div>{{/if}}\n          <div class="content-item-meta">{{size_label}} \xb7 {{tags_label}} \xb7 {{created_label}}</div>\n          <div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap;">\n            <button type="button" class="trellis-btn trellis-btn-sm" data-download="/digital-commons/resources/{{id}}/download" data-download-as="{{name}}">\u2b07</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-prompt="Rate 1\u20135:" data-prompt-field="rating" data-post="/digital-commons/resources/{{id}}/rate">\u2605</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-post="/digital-commons/resources/{{id}}/share">\ud83d\udce1</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/digital-commons/resources/{{id}}" data-confirm="Delete &quot;{{name}}&quot;?">\ud83d\uddd1\ufe0f</button>\n          </div>\n        </div>\n        {{else}}\n        <p class="content-item-meta">No results.</p>\n        {{/each}}\n      </div>\n    </div>\n\n    <div data-tab-pane="trending" style="display:none;">\n      <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;">\n        {{#each trending.trending}}\n        <div class="content-item">\n          <div class="content-item-title">{{name}}</div>\n          <div class="content-item-meta">{{type}} \xb7 \u2605 {{rating}} \xb7 {{download_count}} downloads</div>\n          {{#if license}}<div class="content-item-meta">License: {{license}}</div>{{/if}}\n          <div class="content-item-meta">{{size_label}} \xb7 {{tags_label}} \xb7 {{created_label}}</div>\n          <div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap;">\n            <button type="button" class="trellis-btn trellis-btn-sm" data-download="/digital-commons/resources/{{id}}/download" data-download-as="{{name}}">\u2b07</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-prompt="Rate 1\u20135:" data-prompt-field="rating" data-post="/digital-commons/resources/{{id}}/rate">\u2605</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-post="/digital-commons/resources/{{id}}/share">\ud83d\udce1</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/digital-commons/resources/{{id}}" data-confirm="Delete &quot;{{name}}&quot;?">\ud83d\uddd1\ufe0f</button>\n          </div>\n        </div>\n        {{else}}\n        <p class="content-item-meta">Nothing trending in the last 7 days.</p>\n        {{/each}}\n      </div>\n    </div>\n\n    <div data-tab-pane="upload" style="display:none;">\n      <form data-form style="max-width:520px;display:flex;flex-direction:column;gap:10px;">\n        <label style="font-size:0.8rem;">Name<input name="name" class="form-input" placeholder="Resource name" required style="width:100%;"></label>\n        <label style="font-size:0.8rem;">Type<select name="type" class="form-select" style="width:100%;">\n          <option value="document">document</option><option value="image">image</option><option value="video">video</option>\n          <option value="audio">audio</option><option value="dataset">dataset</option><option value="code">code</option><option value="other">other</option>\n        </select></label>\n        <label style="font-size:0.8rem;">Description<textarea name="description" class="form-input" rows="3" style="width:100%;"></textarea></label>\n        <label style="font-size:0.8rem;">License<input name="license" class="form-input" placeholder="MIT, CC-BY\u2026" style="width:100%;"></label>\n        <label style="font-size:0.8rem;">Tags<input name="tags" class="form-input" placeholder="comma-separated" style="width:100%;"></label>\n        <label style="font-size:0.8rem;">Group<select name="group" class="form-select" style="width:100%;">\n          <option value="">\u2014 none \u2014</option>\n          {{#each groups.groups}}<option value="{{slug}}">{{name}}</option>{{/each}}\n        </select></label>\n        <label style="font-size:0.8rem;">Visibility<select name="permission_level" class="form-select" style="width:100%;">\n          <option value="public">public</option><option value="private">private</option><option value="collaborative">collaborative</option>\n        </select></label>\n        <label style="font-size:0.8rem;">File<input name="file" type="file" class="form-input" style="width:100%;"></label>\n        <div><button type="button" class="trellis-btn trellis-btn-sm" data-upload="/digital-commons/resources">Create resource + upload</button></div>\n      </form>\n    </div>\n\n    <div data-tab-pane="groups" style="display:none;">\n      <form data-form data-collect data-post="/digital-commons/groups" style="display:flex;gap:6px;margin-bottom:14px;flex-wrap:wrap;">\n        <input name="name" placeholder="New group name *" required style="flex:2;min-width:160px;padding:6px 8px;font-size:0.85rem;">\n        <input name="description" placeholder="Description (optional)" style="flex:3;min-width:200px;padding:6px 8px;font-size:0.85rem;">\n        <button type="button" class="trellis-btn trellis-btn-sm">Create group</button>\n      </form>\n      {{#each groups.groups}}\n      <div class="content-item" style="margin-bottom:10px;">\n        <div class="content-item-title">\ud83d\udc65 {{name}}</div>\n        <div class="content-item-meta">{{member_count}} member{{#if member_count}}s{{/if}} \xb7 {{resource_count}} resource{{#if resource_count}}s{{/if}}{{#if description}} \xb7 {{description}}{{/if}}</div>\n        <div style="display:flex;gap:8px;margin-top:6px;align-items:center;">\n          <button type="button" class="trellis-btn trellis-btn-sm" data-post="/digital-commons/groups/{{slug}}/join" data-method="POST" data-refresh>Join</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" data-post="/digital-commons/groups/{{slug}}/leave" data-method="POST" data-refresh>Leave</button>\n        </div>\n      </div>\n      {{else}}\n      <p class="content-item-meta">No commons groups yet.</p>\n      {{/each}}\n    </div>\n\n  </div>\n</div>\n','<div style="font-size:0.85rem;">\n  <h4 class="village-subhead">Node admin \u2014 {{nodes.nodes.length}} node(s)</h4>\n  {{#each nodes.nodes}}\n  <div class="village-card" style="margin-bottom:12px;">\n    <div style="display:flex;justify-content:space-between;align-items:center;">\n      <span>{{display_name}} \u2014 {{address}}</span>\n      <span class="village-chip">{{status}}</span>\n    </div>\n\n    <h5 class="village-subhead" style="margin-top:10px;">Traffic (24h)</h5>\n    <div class="village-stats">\n      <span class="village-chip">requests: {{traffic.requests}}</span>\n      <span class="village-chip">visitors: {{traffic.visitors}}</span>\n      <span class="village-chip">bandwidth: {{traffic.bandwidth}}</span>\n      <span class="village-chip">errors: {{traffic.errors}}</span>\n    </div>\n    {{#each traffic.pages}}\n    <div class="village-hint" style="margin-top:4px;">\u2022 {{label}} \u2014 {{count}}</div>\n    {{/each}}\n\n    <h5 class="village-subhead" style="margin-top:10px;">Node users</h5>\n    {{#if users_available}}\n      {{#each users}}\n      <div style="display:flex;gap:8px;align-items:center;padding:2px 0;">\n        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>\n        <select class="form-select" style="width:auto;" data-method="PUT" data-change-field="role" data-change-post="{{proxy}}users/{{id}}/role">\n          {{#each role_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{value}}</option>{{/each}}\n        </select>\n      </div>\n      {{else}}\n      <p class="village-hint">No users.</p>\n      {{/each}}\n      {{#if users_overflow}}<p class="village-hint">\u2026and {{users_overflow}} more</p>{{/if}}\n    {{else}}\n      <p class="village-hint">User admin unavailable on this node.</p>\n    {{/if}}\n\n    {{#if village}}\n    <h5 class="village-subhead" style="margin-top:10px;">Village</h5>\n    <div class="village-stats">\n      <span class="village-chip">village: {{village.name}}</span>\n      <span class="village-chip">hosted: {{#if village.hosted}}yes{{else}}no{{/if}}</span>\n      <span class="village-chip">members: {{village.member_count}}</span>\n      {{#if village.geo_label}}<span class="village-chip">geo: {{village.geo_label}}</span>{{/if}}\n    </div>\n    <div style="margin-top:6px;">\n      {{#each village.vitals}}\n      <div style="display:flex;align-items:center;gap:6px;">\n        <span style="width:52px;" class="village-hint">{{key}}</span>\n        <div style="flex:1;background:#3a3f44;border-radius:3px;height:8px;overflow:hidden;">\n          <div style="height:8px;border-radius:3px;width:{{pct}}%;background:{{color}};"></div>\n        </div>\n      </div>\n      {{/each}}\n    </div>\n\n    {{#if village.members}}\n    <h5 class="village-subhead" style="margin-top:10px;">Village members ({{village.members.length}})</h5>\n    {{#each village.members}}\n    <div style="display:flex;gap:8px;align-items:center;padding:2px 0;">\n      <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>\n      <select class="form-select" style="width:auto;" data-method="POST" data-change-field="role" data-change-post="{{proxy}}village/role/{{user_id}}">\n        {{#each role_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{value}}</option>{{/each}}\n      </select>\n    </div>\n    {{/each}}\n    {{/if}}\n\n    {{#if village.petitions}}\n    <h5 class="village-subhead" style="margin-top:10px;">Pending petitions ({{village.petitions.length}})</h5>\n    {{#each village.petitions}}\n    <div style="display:flex;gap:6px;align-items:center;padding:2px 0;">\n      <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>\n      <button type="button" class="village-btn" data-post="{{proxy}}village/petitions/{{id}}/approve">\u2713</button>\n      <button type="button" class="village-btn" data-post="{{proxy}}village/petitions/{{id}}/deny">\u2717</button>\n    </div>\n    {{/each}}\n    {{/if}}\n\n    <div style="margin-top:8px;display:flex;gap:6px;flex-wrap:wrap;">\n      {{#ifeq village.hosted true}}{{else}}<button type="button" class="village-btn" data-post="{{proxy}}village/host" data-body=\'{"hosted":true}\'>Host village</button>{{/ifeq}}\n      {{#ifeq village.hosted true}}<button type="button" class="village-btn" data-post="{{proxy}}village/host" data-body=\'{"hosted":false}\'>Unhost village</button>{{/ifeq}}\n      <button type="button" class="village-btn" data-prompt="Invite village member by email:" data-prompt-field="email" data-post="{{proxy}}village/invite">Invite</button>\n      <button type="button" class="village-btn" data-confirm="Reset the village geomap?" data-post="{{proxy}}village/reset" data-body=\'{"confirm":"reset-geomap"}\'>Reset geomap</button>\n      <button type="button" class="village-btn" data-confirm="Reseed the village world?" data-post="{{proxy}}village/reseed" data-body=\'{"confirm":"reseed-world"}\'>Reseed world</button>\n    </div>\n    {{/if}}\n  </div>\n  {{else}}\n  <p class="village-hint">No nodes have enabled remote administration.</p>\n  {{/each}}\n</div>\n','<div style="display:flex;gap:12px;margin-bottom:12px;flex-wrap:wrap;">\n  <div class="content-item" style="flex:1;min-width:90px;text-align:center;">\n    <div style="font-size:1.4rem;font-weight:bold;">{{diag.summary.pass}}</div>\n    <div class="content-item-meta">Pass</div>\n  </div>\n  <div class="content-item" style="flex:1;min-width:90px;text-align:center;">\n    <div style="font-size:1.4rem;font-weight:bold;">{{diag.summary.warn}}</div>\n    <div class="content-item-meta">Warn</div>\n  </div>\n  <div class="content-item" style="flex:1;min-width:90px;text-align:center;">\n    <div style="font-size:1.4rem;font-weight:bold;">{{diag.summary.fail}}</div>\n    <div class="content-item-meta">Fail</div>\n  </div>\n</div>\n{{#if diag.ran_at}}\n<div class="content-item-meta" style="margin-bottom:8px;">Ran {{diag.ran_at}}{{#if diag.node}} \xb7 {{diag.node}}{{/if}}</div>\n{{/if}}\n\n<div class="diagnostics-section-label" style="margin:12px 0 6px;">SERVER CHECKS</div>\n{{#each diag.checks}}\n<div class="diagnostics-check diagnostics-{{status}}">\n  <span class="diagnostics-name">{{name}}</span>\n  <span class="diagnostics-detail">{{detail}}</span>\n</div>\n{{else}}\n<div class="content-item-meta">No check results \u2014 admin role required or checks unavailable.</div>\n{{/each}}\n\n<div class="diagnostics-section-label" style="margin:16px 0 6px;">WIDGET CHANNELS</div>\n<div data-probe-url="/profile" data-probe-label="Profile">\u2026</div>\n<div data-probe-url="/page-config" data-probe-label="Page config">\u2026</div>\n<div data-probe-url="/rendering-config" data-probe-label="Rendering config">\u2026</div>\n<div data-probe-url="/stats" data-probe-label="Site stats">\u2026</div>\n<div data-probe-url="/users" data-probe-label="User management">\u2026</div>\n<div data-probe-url="/assets/user" data-probe-label="Media library">\u2026</div>\n<div data-probe-url="/content/blog" data-probe-label="Blog">\u2026</div>\n<div data-probe-url="/content/projects" data-probe-label="Projects">\u2026</div>\n<div data-probe-url="/content/events" data-probe-label="Events">\u2026</div>\n<div data-probe-url="/content/gallery" data-probe-label="Media gallery">\u2026</div>\n<div data-probe-url="/content/merch" data-probe-label="Merch">\u2026</div>\n<div data-probe-url="/content/statuses" data-probe-label="Statuses">\u2026</div>\n<div data-probe-url="/content/songs" data-probe-label="Music library">\u2026</div>\n<div data-probe-url="/content/venues" data-probe-label="Venues">\u2026</div>\n<div data-probe-url="/content/timeline" data-probe-label="Timeline">\u2026</div>\n<div data-probe-url="/admin/series" data-probe-label="Series">\u2026</div>\n<div data-probe-url="/admin/comments" data-probe-label="Comments">\u2026</div>\n<div data-probe-url="/admin/messages" data-probe-label="Messages">\u2026</div>\n<div data-probe-url="/admin/fans" data-probe-label="Fans">\u2026</div>\n<div data-probe-url="/admin/fan-groups" data-probe-label="Fan groups">\u2026</div>\n<div data-probe-url="/admin/newsletter-subscribers" data-probe-label="Newsletter">\u2026</div>\n<div data-probe-url="/admin/merch-sales" data-probe-label="Merch sales">\u2026</div>\n<div data-probe-url="/admin/donations" data-probe-label="Donations">\u2026</div>\n<div data-probe-url="/admin/payment-settings" data-probe-label="Payment settings">\u2026</div>\n<div data-probe-url="/admin/website-requests" data-probe-label="Website requests">\u2026</div>\n<div data-probe-url="/admin/site-config" data-probe-label="Site config">\u2026</div>\n<div data-probe-url="/admin/analytics/summary" data-probe-label="Analytics">\u2026</div>\n<div data-probe-url="/dashboard/logs" data-probe-label="Log viewer">\u2026</div>\n<div data-probe-url="/support/tickets" data-probe-label="Support tickets">\u2026</div>\n<div data-probe-url="/admin/nodes" data-probe-label="Node monitor">\u2026</div>\n<div data-probe-url="/admin/nodes/metrics/summary" data-probe-label="Node metrics">\u2026</div>\n<div data-probe-url="/reputation/token" data-probe-label="Reputation">\u2026</div>\n<div data-probe-url="/digital-commons/resources" data-probe-label="Digital commons">\u2026</div>\n<div data-probe-url="/admin/diagnostics" data-probe-label="Diagnostics">\u2026</div>\n','<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">\n  <button type="button" class="tab-button active" data-tab="board">Board</button>\n  <button type="button" class="tab-button" data-tab="start">Start Instance</button>\n</div>\n\n<div data-tab-pane="board">\n  {{#each board}}\n  <div class="content-item" style="margin-bottom:10px;">\n    <div class="content-item-title">{{name}} <span class="content-item-meta">({{key}})</span></div>\n    <div style="display:flex;flex-wrap:wrap;gap:4px;margin:6px 0 8px;">\n      {{#each stages}}\n      <span class="wf-stage{{#ifeq terminal true}} wf-stage-terminal{{/ifeq}}" style="font-size:0.72rem;padding:2px 8px;border-radius:10px;border:1px solid rgba(128,128,128,0.35);opacity:{{#ifeq terminal true}}0.75{{else}}1{{/ifeq}};">{{label}}</span>\n      {{/each}}\n    </div>\n    {{#each instances}}\n    <div style="border-left:3px solid rgba(90,140,90,0.6);padding:4px 8px;margin:4px 0;background:rgba(255,255,255,0.03);">\n      <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">\n        <strong>#{{id}}</strong>\n        <span class="content-item-meta">{{subject_type}}{{#if subject_id}} \xb7 {{subject_id}}{{/if}}</span>\n        <span class="wf-stage" style="font-size:0.72rem;padding:2px 8px;border-radius:10px;border:1px solid rgba(90,140,220,0.5);">{{stage_label}}</span>\n        <span class="content-item-meta">{{updated_at}}</span>\n      </div>\n      <div style="display:flex;gap:4px;margin-top:4px;flex-wrap:wrap;">\n        {{#each allowed_targets}}\n        <button type="button" class="tab-button" style="font-size:0.72rem;"\n          data-post="/workflows/instances/{{id}}/transition"\n          data-body=\'{"to":"{{to}}"}\'\n          data-prompt="Note (optional)"\n          data-prompt-field="note"\n          data-confirm="Move to {{label}}?">\u2192 {{label}}</button>\n        {{else}}\n        <span class="content-item-meta" style="font-size:0.72rem;">no actions available to you</span>\n        {{/each}}\n        <button type="button" class="tab-button" style="font-size:0.72rem;opacity:0.7;"\n          data-detail="/workflows/instances/{{id}}"\n          data-detail-out="wf-detail-{{id}}">history</button>\n      </div>\n      <div data-detail-scope data-detail-out="wf-detail-{{id}}" style="margin-top:4px;"></div>\n    </div>\n    {{else}}\n    <div class="content-item-meta" style="font-size:0.8rem;">No active instances.</div>\n    {{/each}}\n  </div>\n  {{else}}\n  <div class="content-item-meta">No workflow definitions yet.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="start" style="display:none;">\n  <form data-form data-post="/workflows/instances" data-collect style="display:grid;gap:8px;max-width:520px;">\n    <label>Pipeline\n      <select name="workflow" required>\n        {{#each board}}<option value="{{key}}">{{name}}</option>{{/each}}\n      </select>\n    </label>\n    <label>Subject type <input name="subject_type" value="generic" /></label>\n    <label>Subject ID <input name="subject_id" /></label>\n    <button type="submit" class="tab-button">Start instance</button>\n  </form>\n</div>\n','<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">\n  <button type="button" class="tab-button active" data-tab="assets">Assets</button>\n  <button type="button" class="tab-button" data-tab="book">Book</button>\n  <button type="button" class="tab-button" data-tab="roster">Roster</button>\n</div>\n\n<div data-tab-pane="assets">\n  <table class="data-table" style="width:100%;font-size:0.85rem;">\n    <thead><tr style="text-align:left;opacity:0.7;">\n      <th style="padding:4px 6px;">Asset</th><th style="padding:4px 6px;">Kind</th>\n      <th style="padding:4px 6px;">Buffer</th><th style="padding:4px 6px;">Cap</th>\n    </tr></thead>\n    <tbody>\n      {{#each assets}}\n      <tr style="border-top:1px solid rgba(128,128,128,0.12);">\n        <td style="padding:6px;">{{name}} <span class="content-item-meta">({{key}})</span></td>\n        <td style="padding:6px;">{{kind}}</td>\n        <td style="padding:6px;">{{buffer_min}}m</td>\n        <td style="padding:6px;">{{capacity}}</td>\n      </tr>\n      {{else}}<tr><td colspan="4" style="padding:12px;opacity:0.7;">No assets defined.</td></tr>{{/each}}\n    </tbody>\n  </table>\n  <h4 style="margin-top:14px;">Upcoming bookings</h4>\n  {{#each bookings}}\n  <div class="content-item" style="margin-bottom:4px;">\n    <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">\n      <strong>#{{id}}</strong>\n      <span>{{starts_at}} \u2192 {{ends_at}}</span>\n      <span class="content-item-meta">{{holder_label}}{{#if note}} \xb7 {{note}}{{/if}}</span>\n      <span class="wf-stage" style="font-size:0.72rem;padding:1px 8px;border-radius:10px;border:1px solid rgba(128,128,128,0.4);">{{status}}</span>\n      {{#ifeq status confirmed}}\n      <button type="button" class="tab-button" style="font-size:0.72rem;"\n        data-method="DELETE" data-post="/schedule/bookings/{{id}}"\n        data-confirm="Cancel booking #{{id}}?">cancel</button>\n      {{/ifeq}}\n    </div>\n  </div>\n  {{else}}<div class="content-item-meta">No bookings.</div>{{/each}}\n</div>\n\n<div data-tab-pane="book" style="display:none;">\n  <form data-form data-post="/schedule/bookings" data-collect style="display:grid;gap:8px;max-width:480px;">\n    <label>Asset\n      <select name="asset" required>\n        {{#each assets}}<option value="{{key}}">{{name}}</option>{{/each}}\n      </select>\n    </label>\n    <label>Starts <input name="starts_at" type="datetime-local" required /></label>\n    <label>Ends <input name="ends_at" type="datetime-local" required /></label>\n    <label>Note <input name="note" /></label>\n    <label>Reference type <input name="ref_type" placeholder="job / booking / shift\u2026" /></label>\n    <label>Reference ID <input name="ref_id" /></label>\n    <button type="submit" class="tab-button">Book asset</button>\n  </form>\n  <div class="content-item-meta" style="margin-top:6px;">Times are interpreted in your local timezone.</div>\n</div>\n\n<div data-tab-pane="roster" style="display:none;">\n  <form data-form data-post="/schedule/shifts" data-collect style="display:grid;gap:8px;max-width:480px;margin-bottom:14px;">\n    <label>Role <input name="role" placeholder="clerk / driver / guide\u2026" /></label>\n    <label>Label <input name="label" placeholder="optional name" /></label>\n    <label>Starts <input name="starts_at" type="datetime-local" required /></label>\n    <label>Ends <input name="ends_at" type="datetime-local" required /></label>\n    <label>Note <input name="note" /></label>\n    <button type="submit" class="tab-button">Add shift</button>\n  </form>\n  {{#each shifts}}\n  <div class="content-item" style="margin-bottom:4px;">\n    <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">\n      <strong>#{{id}}</strong>\n      <span>{{starts_at}} \u2192 {{ends_at}}</span>\n      <span class="content-item-meta">{{#if role}}{{role}}{{/if}}{{#if label}} \xb7 {{label}}{{/if}}{{#if note}} \xb7 {{note}}{{/if}}</span>\n      <button type="button" class="tab-button" style="font-size:0.72rem;"\n        data-method="DELETE" data-post="/schedule/shifts/{{id}}"\n        data-confirm="Delete shift #{{id}}?">delete</button>\n    </div>\n  </div>\n  {{else}}<div class="content-item-meta">No shifts in range.</div>{{/each}}\n</div>\n','<div class="catalog-list">\n{{#each items}}\n<div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.18);">\n  <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;">\n    <strong style="font-size:0.9rem;">{{name}}</strong>\n    <span style="font-size:0.85rem;opacity:0.85;">{{price_cents}} &#162; {{currency}}</span>\n  </div>\n  <div style="font-size:0.75rem;opacity:0.65;margin:2px 0;">\n    {{sku}}{{#if stock}} &middot; stock {{stock}}{{/if}}{{#if compare_at_cents}} &middot; was {{compare_at_cents}} &#162;{{/if}}{{#if active}} &middot; live{{else}} &middot; hidden{{/if}}\n  </div>\n  <div style="font-size:0.78rem;opacity:0.8;">{{description}}</div>\n</div>\n{{else}}<p style="opacity:0.7;font-size:0.85rem;">No catalog items yet.</p>{{/each}}\n\n<h3 style="margin:22px 0 8px;font-size:0.85rem;">Add / update product</h3>\n<form data-form style="display:grid;gap:8px;max-width:520px;">\n  <label>SKU <input name="sku" required placeholder="OP1-FIELD" /></label>\n  <label>Name <input name="name" required /></label>\n  <label>Description <input name="description" /></label>\n  <div style="display:flex;gap:8px;">\n    <label style="flex:1;">Price (&#162;) <input name="price_cents" type="number" min="0" value="0" /></label>\n    <label style="flex:1;">Stock <input name="stock" type="number" min="0" /></label>\n  </div>\n  <label><input type="checkbox" name="active" checked /> Active</label>\n  <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/store/catalog">Save product</button>\n</form>\n</div>\n','<div class="driver-ledger">\n<h4 style="margin:0 0 8px;">Driver Shifts</h4>\n{{#each shifts.shifts}}\n<div style="display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>{{label}}</strong> \xb7 {{role}}</span><span>{{starts_at}} \u2192 {{ends_at}}{{#if note}} \xb7 {{note}}{{/if}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No shifts scheduled.</p>{{/each}}\n<h4 style="margin:16px 0 8px;">Ledger Entries</h4>\n{{#each entries.entries}}\n<div style="display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span>{{memo}} <em>({{ref_type}})</em></span><span>{{posted_at}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No entries posted.</p>{{/each}}\n</div>\n','<svg viewBox="0 0 100 64" style="width:100%;height:auto;display:block;background:#0d1117;border-radius:8px;">\n<text x="2" y="1.8" fill="#7dd3fc" font-size="2.6" font-family="sans-serif" font-weight="bold">COLD STORAGE</text>\n<text x="2" y="27.5" fill="#86efac" font-size="2.6" font-family="sans-serif" font-weight="bold">STORAGE UNITS</text>\n<text x="2" y="45.5" fill="#fbbf24" font-size="2.6" font-family="sans-serif" font-weight="bold">RV YARD</text>\n<rect x="48" y="15" width="24" height="10" rx="1.5" fill="#1e293b" stroke="#475569" stroke-width="0.4"/>\n<text x="50" y="20.5" fill="#94a3b8" font-size="2.4" font-family="sans-serif">Office / Lobby</text>\n{#each features}\n{#ifeq properties.name FZ-2 Walk-in Bay}<g>\n<rect x="2" y="3" width="44" height="22" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="3.0" y="6.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="3.0" y="9.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"cold-bay","qty":1}\' style="cursor:pointer;">\n<rect x="3.0" y="21.0" width="42" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="24.0" y="23.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="24.0" y="17.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name FZ-1 Meat Locker}<g>\n<rect x="48" y="3" width="24" height="10" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="49.0" y="6.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="49.0" y="9.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"cold-quarter","qty":1}\' style="cursor:pointer;">\n<rect x="49.0" y="9.0" width="22" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="60.0" y="11.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="60.0" y="11.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name U-101 5x5}<g>\n<rect x="2" y="29" width="18" height="14" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="3.0" y="32.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="3.0" y="35.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"unit-5x5","qty":1}\' style="cursor:pointer;">\n<rect x="3.0" y="39.0" width="16" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="11.0" y="41.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="11.0" y="39.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name U-102 10x10}<g>\n<rect x="22" y="29" width="18" height="14" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="23.0" y="32.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="23.0" y="35.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"unit-10x10","qty":1}\' style="cursor:pointer;">\n<rect x="23.0" y="39.0" width="16" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="31.0" y="41.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="31.0" y="39.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name U-103 10x20}<g>\n<rect x="42" y="29" width="26" height="14" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="43.0" y="32.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="43.0" y="35.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"unit-10x20","qty":1}\' style="cursor:pointer;">\n<rect x="43.0" y="39.0" width="24" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="55.0" y="41.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="55.0" y="39.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name RV-1 Spot A}<g>\n<rect x="2" y="47" width="46" height="15" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="3.0" y="50.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="3.0" y="53.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"rv-spot","qty":1}\' style="cursor:pointer;">\n<rect x="3.0" y="58.0" width="44" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="25.0" y="60.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="25.0" y="57.5" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name RV-2 Spot B}<g>\n<rect x="50" y="47" width="46" height="15" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="51.0" y="50.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="51.0" y="53.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"rv-spot","qty":1}\' style="cursor:pointer;">\n<rect x="51.0" y="58.0" width="44" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="73.0" y="60.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="73.0" y="57.5" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}\n{else}<text x="4" y="10" fill="#94a3b8" font-size="3" font-family="sans-serif">No units published yet.</text>{/each}\n<text x="2" y="62.5" fill="#64748b" font-size="2.2" font-family="sans-serif">Green = available \xb7 Gray = occupied \xb7 Amber = cold/RV \xb7 Click ADD TO CART on an available unit</text>\n</svg>\n<p style="font-size:0.85rem;margin:10px 0 0;">Units are monthly rentals \u2014 added to your cart, then checkout at <a href="/cart">/cart</a>. Sign-in required to rent.</p>\n','<div class="folio-view">\n<h4 style="margin:0 0 8px;">My Folio \u2014 Orders &amp; Charges</h4>\n{{#each orders}}\n<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>#{{order_number}}</strong> \xb7 {{created_at}}</span>\n  <span>{{status}} \xb7 {{total_cents}}\xa2</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No charges on your folio.</p>{{/each}}\n</div>\n','<div class="gate-log">\n<h4 style="margin:0 0 8px;">Orders &amp; Gate Events</h4>\n{{#each orders}}\n<div data-form style="display:flex;justify-content:space-between;align-items:center;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>#{{order_number}}</strong> \xb7 {{guest_email}} \xb7 {{created_at}}</span>\n  <span>{{status}} \xb7 {{total_cents}}\xa2\n    {{#ifeq status pending}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-post="/admin/store/orders/{{id}}/status" data-body=\'{"status":"paid"}\'>Mark paid</button>{{/ifeq}}\n  </span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No orders yet.</p>{{/each}}\n</div>\n','<div class="grant-board">\n<h4 style="margin:0 0 8px;">Grant Drawdown Instances</h4>\n{{#each instances}}\n<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>{{subject_type}} #{{subject_id}}</strong> \xb7 {{current_stage}}</span>\n  <span>{{status}} \xb7 {{updated_at}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No drawdowns.</p>{{/each}}\n</div>\n','<div class="housekeeping">\n<h4 style="margin:0 0 8px;">Cabin Turnover</h4>\n{{#each features}}\n<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>{{properties.name}}</strong> \xb7 {{properties.bed_config}}</span>\n  <span>{{#ifeq properties.housekeeping_state dirty}}<span style="color:#e05555;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state cleaning}}<span style="color:#e0a030;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state inspected}}<span style="color:#4a9eff;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state ready}}<span style="color:#4af626;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state}}<span>{{properties.housekeeping_state}}</span>{{/ifeq}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No cabins.</p>{{/each}}\n</div>\n','<div class="ledger-view">\n<h4 style="margin:0 0 8px;">Trial Balance</h4>\n{{#each tb.accounts}}\n<div style="display:flex;justify-content:space-between;padding:5px 0;border-bottom:1px solid rgba(128,128,128,0.1);font-size:0.8rem;">\n  <span><strong>{{code}}</strong> {{name}} <em>({{type}})</em></span>\n  <span>{{balance_cents}}\xa2</span>\n</div>\n{{/each}}\n<p style="font-size:0.78rem;opacity:0.7;margin:6px 0 14px;">Debits {{tb.total_debits_cents}}\xa2 \xb7 Credits {{tb.total_credits_cents}}\xa2 \xb7 {{#ifeq tb.balanced true}}<span style="color:#4af626;">BALANCED</span>{{/ifeq}}{{#ifeq tb.balanced false}}<span style="color:#e05555;">OUT OF BALANCE</span>{{/ifeq}}</p>\n<h4 style="margin:0 0 8px;">Recent Entries</h4>\n{{#each entries.entries}}\n<div style="display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.8rem;">\n  <span>#{{id}} {{memo}} <em>({{ref_type}})</em></span><span>{{posted_at}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No entries.</p>{{/each}}\n</div>\n','<div class="odontogram">\n<div style="margin-bottom:10px;">\n  <label style="font-size:0.75rem;opacity:0.7;">Patient chart: </label>\n  <select data-set="chart" data-refresh style="padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    <option value="">Select patient\u2026</option>\n    {{#each charts.items}}<option value="{{id}}">{{label}}</option>{{/each}}\n  </select>\n</div>\n{{#if chart.item}}\n<div style="border:2px solid #334155;border-radius:8px;padding:10px;background:#111827;">\n  <div style="display:flex;justify-content:space-between;gap:8px;">\n    <div style="display:flex;flex-direction:column;gap:3px;">\n      <div style="display:flex;gap:3px;"><div data-var="tooth=18" title="Tooth 18" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 18}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.18}}<span>{{chart.fields.odontogram.18}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=17" title="Tooth 17" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 17}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.17}}<span>{{chart.fields.odontogram.17}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=16" title="Tooth 16" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 16}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.16}}<span>{{chart.fields.odontogram.16}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=15" title="Tooth 15" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 15}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.15}}<span>{{chart.fields.odontogram.15}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=14" title="Tooth 14" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 14}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.14}}<span>{{chart.fields.odontogram.14}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=13" title="Tooth 13" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 13}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.13}}<span>{{chart.fields.odontogram.13}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=12" title="Tooth 12" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 12}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.12}}<span>{{chart.fields.odontogram.12}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=11" title="Tooth 11" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 11}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.11}}<span>{{chart.fields.odontogram.11}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div></div>\n      <div style="display:flex;gap:3px;"><div data-var="tooth=48" title="Tooth 48" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 48}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.48}}<span>{{chart.fields.odontogram.48}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=47" title="Tooth 47" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 47}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.47}}<span>{{chart.fields.odontogram.47}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=46" title="Tooth 46" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 46}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.46}}<span>{{chart.fields.odontogram.46}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=45" title="Tooth 45" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 45}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.45}}<span>{{chart.fields.odontogram.45}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=44" title="Tooth 44" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 44}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.44}}<span>{{chart.fields.odontogram.44}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=43" title="Tooth 43" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 43}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.43}}<span>{{chart.fields.odontogram.43}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=42" title="Tooth 42" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 42}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.42}}<span>{{chart.fields.odontogram.42}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=41" title="Tooth 41" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 41}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.41}}<span>{{chart.fields.odontogram.41}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div></div>\n    </div>\n    <div style="display:flex;flex-direction:column;gap:3px;">\n      <div style="display:flex;gap:3px;"><div data-var="tooth=21" title="Tooth 21" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 21}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.21}}<span>{{chart.fields.odontogram.21}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=22" title="Tooth 22" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 22}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.22}}<span>{{chart.fields.odontogram.22}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=23" title="Tooth 23" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 23}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.23}}<span>{{chart.fields.odontogram.23}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=24" title="Tooth 24" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 24}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.24}}<span>{{chart.fields.odontogram.24}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=25" title="Tooth 25" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 25}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.25}}<span>{{chart.fields.odontogram.25}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=26" title="Tooth 26" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 26}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.26}}<span>{{chart.fields.odontogram.26}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=27" title="Tooth 27" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 27}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.27}}<span>{{chart.fields.odontogram.27}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=28" title="Tooth 28" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 28}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.28}}<span>{{chart.fields.odontogram.28}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div></div>\n      <div style="display:flex;gap:3px;"><div data-var="tooth=31" title="Tooth 31" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 31}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.31}}<span>{{chart.fields.odontogram.31}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=32" title="Tooth 32" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 32}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.32}}<span>{{chart.fields.odontogram.32}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=33" title="Tooth 33" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 33}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.33}}<span>{{chart.fields.odontogram.33}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=34" title="Tooth 34" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 34}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.34}}<span>{{chart.fields.odontogram.34}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=35" title="Tooth 35" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 35}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.35}}<span>{{chart.fields.odontogram.35}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=36" title="Tooth 36" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 36}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.36}}<span>{{chart.fields.odontogram.36}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=37" title="Tooth 37" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 37}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.37}}<span>{{chart.fields.odontogram.37}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=38" title="Tooth 38" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 38}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.38}}<span>{{chart.fields.odontogram.38}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div></div>\n    </div>\n  </div>\n  <div style="display:flex;justify-content:space-between;font-size:0.6rem;opacity:0.5;margin-top:4px;"><span>RIGHT</span><span>LEFT</span></div>\n</div>\n{{#if tooth}}\n<div style="margin-top:10px;padding:8px;border:1px solid #334155;border-radius:6px;">\n  <div style="font-size:0.75rem;margin-bottom:6px;">Tooth <strong>{{tooth}}</strong> \u2014 set condition:</div>\n  <div style="display:flex;gap:6px;flex-wrap:wrap;">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":"MOD"}}}\'>Filling</button><button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":"AMALGAM"}}}\'>Amalgam</button><button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":"CROWN"}}}\'>Crown</button><button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":"SEAL"}}}\'>Sealant</button><button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":"MISS"}}}\'>Missing</button><button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":null}}}\'>Clear</button>\n  </div>\n</div>\n{{/if}}\n<p style="font-size:0.72rem;opacity:0.6;margin-top:8px;">Chart fields are vault-encrypted; odontogram is a restricted field.</p>\n{{else}}\n<p style="opacity:0.6;font-size:0.85rem;">Select a patient chart to open the odontogram.</p>\n{{/if}}\n</div>\n','<div>\n  <details style="margin-bottom:12px;">\n    <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ Upload asset</summary>\n    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n      <input type="file" name="file" data-file="file" style="width:100%;margin-bottom:6px;">\n      <input type="text" name="title" placeholder="Title" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="text" name="tags" placeholder="Tags (comma separated)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="text" name="description" placeholder="Description (optional)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <button type="button" class="trellis-btn trellis-btn-sm" data-upload="/library/upload">Upload</button>\n    </div>\n  </details>\n\n  {{#each assets.assets}}\n  <div style="display:flex;align-items:center;gap:10px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <div style="flex-shrink:0;width:40px;height:40px;border-radius:6px;background:rgba(128,128,128,0.12);display:flex;align-items:center;justify-content:center;font-size:0.65rem;text-transform:uppercase;">\n      {{#ifeq kind image}}img{{else}}{{kind}}{{/ifeq}}\n    </div>\n    <div style="flex:1;min-width:0;">\n      <div style="font-size:0.85rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.72rem;opacity:0.65;">\n        {{filename}} \xb7 {{kind}}{{#each tags}} \xb7 {{this}}{{/each}}\n      </div>\n    </div>\n    <a class="trellis-btn trellis-btn-sm" href="{{path}}" target="_blank" rel="noopener" style="text-decoration:none;">Open</a>\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-method="DELETE" data-confirm="Delete this asset? The file stays on disk." data-post="/content/library/{{slug}}">Delete</button>\n  </div>\n  {{else}}\n  <p style="opacity:0.6;">No assets yet \u2014 upload the scattered images, articles and documents here.</p>\n  {{/each}}\n</div>\n','<div>\n  <details style="margin-bottom:12px;">\n    <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ Add release date</summary>\n    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n      <input type="text" name="title" placeholder="Title (e.g. Issue 12, Special edition)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="date" name="date" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="text" name="edition" placeholder="Edition label (optional, e.g. colour)" style="width:100%;margin-bottom:8px;box-sizing:border-box;">\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/content/releases">Add release</button>\n    </div>\n  </details>\n\n  {{#each items.items}}\n  <div data-form style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);flex-wrap:wrap;">\n    <div style="flex:1;min-width:140px;">\n      <div style="font-size:0.85rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.72rem;opacity:0.65;">\n        {{date}}{{#if edition}} \xb7 {{edition}}{{/if}}{{#if status}} \xb7 {{status}}{{/if}}\n      </div>\n    </div>\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-method="DELETE" data-confirm="Delete this release date?" data-post="/content/releases/{{slug}}">Delete</button>\n  </div>\n  {{else}}\n  <p style="opacity:0.6;">No release dates yet \u2014 the countdown shows \u201ccoming soon\u201d until you add the next issue.</p>\n  {{/each}}\n</div>\n','<div>\n  <details style="margin-bottom:14px;">\n    <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ New document</summary>\n    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n      <input type="text" name="title" placeholder="Title" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <select name="kind" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n        <option value="article">Article</option>\n        <option value="artwork">Artwork</option>\n        <option value="letter">Letter</option>\n        <option value="photo">Photo</option>\n        <option value="column">Column</option>\n        <option value="want_ad">Want ad</option>\n        <option value="crossword">Crossword</option>\n        <option value="doodle">Doodle</option>\n        <option value="retraction">Retraction</option>\n        <option value="other">Other</option>\n      </select>\n      <input type="text" name="assigned_to" placeholder="Assign to (name/email, optional)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="text" name="media" placeholder="Media URLs, comma-separated (artwork/photo/doodle)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <textarea name="body" placeholder="Draft text or caption\u2026" rows="5" style="width:100%;margin-bottom:8px;box-sizing:border-box;"></textarea>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/pencraft/docs">Create draft</button>\n    </div>\n  </details>\n\n  <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:10px;">\n    {{#each board.draft}}\n    <div style="padding:8px;border:1px solid rgba(128,128,128,0.2);border-radius:6px;">\n      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">\n        {{kind}}{{#if word_count}} \xb7 {{word_count}}w{{/if}}{{#if by_name}} \xb7 {{by_name}}{{/if}}{{#if assigned_to}} \u2192 {{assigned_to}}{{/if}}\n      </div>\n      <div style="display:flex;gap:4px;flex-wrap:wrap;">\n        <button type="button" class="trellis-btn trellis-btn-sm" data-post="/pencraft/docs/{{slug}}/submit">Submit</button>\n        <button type="button" class="trellis-btn trellis-btn-sm" data-method="DELETE" data-confirm="Delete this draft?" data-post="/pencraft/docs/{{slug}}">\u2715</button>\n      </div>\n    </div>\n    {{/each}}\n\n    {{#each board.in_review}}\n    <div style="padding:8px;border:1px solid rgba(200,160,40,0.45);border-radius:6px;">\n      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">\n        {{kind}}{{#if word_count}} \xb7 {{word_count}}w{{/if}}{{#if by_name}} \xb7 {{by_name}}{{/if}}\n      </div>\n      <div style="display:flex;gap:4px;flex-wrap:wrap;">\n        <button type="button" class="trellis-btn trellis-btn-sm" data-post="/pencraft/docs/{{slug}}/approve">Approve</button>\n        <button type="button" class="trellis-btn trellis-btn-sm" data-prompt="What needs to change?" data-prompt-field="note" data-post="/pencraft/docs/{{slug}}/request-changes">Changes</button>\n      </div>\n    </div>\n    {{/each}}\n\n    {{#each board.approved}}\n    <div style="padding:8px;border:1px solid rgba(60,160,80,0.45);border-radius:6px;">\n      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">\n        {{kind}}{{#if reviewed_by}} \xb7 \u2713 {{reviewed_by}}{{/if}}\n      </div>\n      <div style="display:flex;gap:4px;flex-wrap:wrap;">\n        <button type="button" class="trellis-btn trellis-btn-sm" data-post="/pencraft/docs/{{slug}}/publish">Publish</button>\n      </div>\n    </div>\n    {{/each}}\n\n    {{#each board.published}}\n    <div style="padding:8px;border:1px solid rgba(128,128,128,0.2);border-radius:6px;opacity:0.85;">\n      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">\n        {{kind}}{{#if word_count}} \xb7 {{word_count}}w{{/if}}{{#if reviewed_by}} \xb7 \u2713 {{reviewed_by}}{{/if}}\n      </div>\n    </div>\n    {{/each}}\n  </div>\n  {{#if board.draft}}{{else}}{{#if board.in_review}}{{else}}{{#if board.approved}}{{else}}{{#if board.published}}{{else}}\n  <p style="opacity:0.6;">No documents yet \u2014 create the first draft above.</p>\n  {{/if}}{{/if}}{{/if}}{{/if}}\n\n  <h3 style="margin:18px 0 8px;font-size:0.9rem;">Issues</h3>\n  <details style="margin-bottom:10px;">\n    <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ New issue</summary>\n    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n      <input type="text" name="title" placeholder="Issue title (e.g. Issue 12)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="date" name="release_date" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="text" name="edition" placeholder="Edition (e.g. colour, b&w)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <textarea name="notes" placeholder="Notes for the printer / layout" rows="2" style="width:100%;margin-bottom:8px;box-sizing:border-box;"></textarea>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/pencraft/issues">Create issue</button>\n    </div>\n  </details>\n\n  {{#each issues.issues}}\n  <div data-form style="padding:10px;border:1px solid rgba(128,128,128,0.2);border-radius:8px;margin-bottom:10px;">\n    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;">\n      <strong style="font-size:0.85rem;">{{title}}</strong>\n      <span style="font-size:0.75rem;opacity:0.65;">\n        {{status}}{{#if release_date}} \xb7 {{release_date}}{{/if}}{{#if edition}} \xb7 {{edition}}{{/if}}\n      </span>\n    </div>\n    {{#if notes}}<div style="font-size:0.72rem;opacity:0.6;margin:3px 0;">{{notes}}</div>{{/if}}\n\n    <div style="font-size:0.72rem;opacity:0.6;margin:8px 0 4px;">\n      Contents \u2014 drag (or focus a row and Alt+&uarr;/&darr;) to set page order, then Save:\n    </div>\n    <div data-sortable data-sort-name="items" style="border:1px dashed rgba(128,128,128,0.3);border-radius:6px;min-height:34px;">\n      {{#each resolved}}\n      <div data-sort-item="{{slug}}" draggable="true" tabindex="0"\n        style="display:flex;align-items:center;gap:8px;padding:6px 8px;border-bottom:1px solid rgba(128,128,128,0.12);font-size:0.8rem;">\n        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">\n          {{title}} <span style="opacity:0.55;">\xb7 {{kind}} \xb7 {{status}}</span>\n        </span>\n        <button type="button" class="trellis-btn trellis-btn-sm"\n          data-method="DELETE" data-confirm="Remove from this issue?" data-post="/pencraft/issues/{{issue_slug}}/items/{{slug}}">\u2715</button>\n      </div>\n      {{else}}\n      <div style="padding:8px;font-size:0.75rem;opacity:0.55;">No documents yet \u2014 add approved or published pieces below.</div>\n      {{/each}}\n    </div>\n\n    <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-top:8px;">\n      <select data-change-post="/pencraft/issues/{{slug}}/items" data-change-field="doc"\n        style="flex:1;min-width:160px;padding:4px 6px;font-size:0.78rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n        <option value="">+ Add document\u2026</option>\n        {{#each available}}<option value="{{slug}}">{{title}} ({{kind}})</option>{{/each}}\n      </select>\n      <select name="status" style="padding:4px 6px;font-size:0.78rem;">\n        <option value="planning"{{#ifeq status planning}} selected{{/ifeq}}>planning</option>\n        <option value="assembling"{{#ifeq status assembling}} selected{{/ifeq}}>assembling</option>\n        <option value="locked"{{#ifeq status locked}} selected{{/ifeq}}>locked</option>\n        <option value="released"{{#ifeq status released}} selected{{/ifeq}}>released</option>\n      </select>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-method="PUT" data-post="/pencraft/issues/{{slug}}">Save</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-method="DELETE" data-confirm="Delete this issue? Documents are kept." data-post="/pencraft/issues/{{slug}}">Delete</button>\n    </div>\n  </div>\n  {{else}}<p style="opacity:0.6;font-size:0.85rem;">No issues yet.</p>{{/each}}\n</div>\n','<div class="order-list">\n{{#each orders.orders}}\n<div data-form style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.18);">\n  <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;">\n    <strong style="font-size:0.9rem;">{{order_number}}</strong>\n    <span style="font-size:0.85rem;opacity:0.85;">{{total_cents}} &#162; {{currency}}</span>\n  </div>\n  <div style="font-size:0.75rem;opacity:0.65;margin:2px 0 6px;">\n    {{status}} &middot; {{created_at}}{{#if po_number}} &middot; PO {{po_number}}{{/if}}\n  </div>\n  <div style="display:flex;gap:6px;align-items:center;">\n    <select name="status" style="padding:4px 8px;font-size:0.8rem;">\n      <option value="pending"{{#ifeq status pending}} selected{{/ifeq}}>pending</option>\n      <option value="paid"{{#ifeq status paid}} selected{{/ifeq}}>paid</option>\n      <option value="fulfilled"{{#ifeq status fulfilled}} selected{{/ifeq}}>fulfilled</option>\n      <option value="refunded"{{#ifeq status refunded}} selected{{/ifeq}}>refunded</option>\n      <option value="cancelled"{{#ifeq status cancelled}} selected{{/ifeq}}>cancelled</option>\n    </select>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n      data-method="PUT" data-post="/admin/store/orders/{{id}}/status">Save</button>\n  </div>\n</div>\n{{else}}<p style="opacity:0.7;font-size:0.85rem;">No orders yet.</p>{{/each}}\n</div>\n','<div class="recall-list">\n<h4 style="margin:0 0 8px;">Patient Workflow Instances</h4>\n{{#each instances}}\n<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>{{subject_type}} #{{subject_id}}</strong> \xb7 {{current_stage}}</span>\n  <span>{{status}} \xb7 {{updated_at}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No instances.</p>{{/each}}\n</div>\n','<div class="store-cart">\n{{#each items}}\n<div data-form style="display:flex;justify-content:space-between;align-items:center;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.85rem;gap:8px;">\n  <span style="flex:1;"><strong>{{item.name}}</strong> \xb7 {{line_total_cents}}\xa2</span>\n  <input name="qty" type="number" min="0" value="{{qty}}" style="width:56px;padding:4px;border-radius:6px;border:1px solid rgba(128,128,128,0.3);background:transparent;color:inherit;">\n  <button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/store/cart/items/{{id}}" data-collect>Update</button>\n  <button type="button" class="trellis-btn trellis-btn-sm" data-method="DELETE" data-post="/store/cart/items/{{id}}">Remove</button>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.85rem;">Your cart is empty \u2014 pick a unit on the <a href="/units">floorplan</a>.</p>{{/each}}\n<p style="font-size:0.9rem;margin:10px 0;">Subtotal: <strong>{{subtotal_cents}}\xa2</strong></p>\n<form data-form="checkout" style="display:flex;flex-direction:column;gap:8px;max-width:340px;">\n  <input name="guest_email" type="email" placeholder="Email for receipt" style="padding:7px;border-radius:6px;border:1px solid rgba(128,128,128,0.3);background:transparent;color:inherit;">\n  <button type="button" class="trellis-btn" data-post="/store/checkout" data-collect data-confirm="Place this order?">Checkout</button>\n</form>\n</div>\n','<div class="nc-wrap" style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div class="nc-head" style="display:flex;align-items:center;gap:10px;padding:12px 16px 10px;border-bottom:1px solid var(--border,rgba(128,128,128,0.2));flex-wrap:wrap;">\n    <strong style="font-size:0.95rem;">Node Console</strong>\n    <select data-set="node" data-cycle data-refresh style="flex:1;min-width:180px;max-width:320px;padding:4px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;" title="Pick a node \u2014 ArrowUp/ArrowDown cycles">\n      <option value="">Select a node\u2026</option>\n      {{#each nodes.nodes}}\n        <option value="{{id}}">{{display_name}} \u2014 {{address}}</option>\n      {{else}}\n        <option value="" disabled>No remote-admin nodes online</option>\n      {{/each}}\n    </select>\n    <span style="font-size:0.75rem;opacity:0.6;">surrogate admin \xb7 signed proxy</span>\n  </div>\n\n  <div class="nc-tabs" style="display:flex;gap:4px;padding:8px 16px 0;flex-wrap:wrap;">\n    <button type="button" class="tab-button active" data-tab="overview">Overview</button>\n    <button type="button" class="tab-button" data-tab="traffic">Traffic</button>\n    <button type="button" class="tab-button" data-tab="village">Village</button>\n    <button type="button" class="tab-button" data-tab="users">Users</button>\n    <button type="button" class="tab-button" data-tab="messages">Messages</button>\n    <button type="button" class="tab-button" data-tab="comments">Comments</button>\n    <button type="button" class="tab-button" data-tab="subs">Subscribers</button>\n    <button type="button" class="tab-button" data-tab="reports">Reports</button>\n    <button type="button" class="tab-button" data-tab="diag">Diagnostics</button>\n  </div>\n\n  <div class="nc-body" style="flex:1;overflow-y:auto;padding:12px 16px;">\n\n    <div data-tab-pane="overview">\n      <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:10px;margin-bottom:14px;">\n        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">\n          <div style="font-size:1.4rem;font-weight:700;">{{overview.pageviews}}</div>\n          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Pageviews</div>\n        </div>\n        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">\n          <div style="font-size:1.4rem;font-weight:700;">{{overview.unique_sessions}}</div>\n          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Sessions</div>\n        </div>\n        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">\n          <div style="font-size:1.4rem;font-weight:700;">{{users.total}}</div>\n          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Users</div>\n        </div>\n        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">\n          <div style="font-size:1.4rem;font-weight:700;">{{reports.open_count}}</div>\n          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Open reports</div>\n        </div>\n      </div>\n      <h5 class="nc-sub" style="margin:0 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Top pages</h5>\n      {{#each overview.top_pages}}\n        <div style="display:flex;justify-content:space-between;padding:4px 0;border-bottom:1px solid rgba(128,128,128,0.12);font-size:0.82rem;">\n          <span>{{page_slug}}</span><span style="opacity:0.7;">{{views}}</span>\n        </div>\n      {{else}}<p style="opacity:0.6;">No analytics yet.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="traffic" style="display:none;">\n      {{#if summary.traffic}}\n      <h5 class="nc-sub" style="margin:0 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Traffic (24h)</h5>\n      <div class="village-stats" style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:10px;">\n        <span class="village-chip">requests: {{summary.traffic.requests}}</span>\n        <span class="village-chip">visitors: {{summary.traffic.visitors}}</span>\n        <span class="village-chip">bandwidth: {{summary.traffic.bandwidth}}</span>\n        <span class="village-chip">errors: {{summary.traffic.errors}}</span>\n      </div>\n      {{#each summary.traffic.pages}}\n      <div class="village-hint" style="margin-top:4px;">\u2022 {{label}} \u2014 {{count}}</div>\n      {{/each}}\n      {{else}}\n      <p style="opacity:0.6;">Traffic stats unavailable for this node.</p>\n      {{/if}}\n    </div>\n\n    <div data-tab-pane="village" style="display:none;">\n      {{#if summary.village}}\n      <h5 class="nc-sub" style="margin:0 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Village \u2014 {{summary.village.name}}</h5>\n      <div class="village-stats" style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:10px;">\n        <span class="village-chip">hosted: {{#if summary.village.hosted}}yes{{else}}no{{/if}}</span>\n        <span class="village-chip">members: {{summary.village.member_count}}</span>\n        {{#if summary.village.geo_label}}<span class="village-chip">geo: {{summary.village.geo_label}}</span>{{/if}}\n      </div>\n      {{#each summary.village.vitals}}\n      <div style="display:flex;align-items:center;gap:6px;margin-bottom:4px;">\n        <span style="width:52px;" class="village-hint">{{key}}</span>\n        <div style="flex:1;background:#3a3f44;border-radius:3px;height:8px;overflow:hidden;">\n          <div style="height:8px;border-radius:3px;width:{{pct}}%;background:{{color}};"></div>\n        </div>\n      </div>\n      {{/each}}\n\n      {{#if summary.village.members}}\n      <h5 class="nc-sub" style="margin:14px 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Village members ({{summary.village.members.length}})</h5>\n      {{#each summary.village.members}}\n      <div style="display:flex;gap:8px;align-items:center;padding:2px 0;">\n        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>\n        <select class="form-select" style="width:auto;" data-method="POST" data-change-field="role" data-change-post="/admin/remote/nodes/{{node}}/proxy/village/role/{{user_id}}">\n          {{#each role_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{value}}</option>{{/each}}\n        </select>\n      </div>\n      {{/each}}\n      {{/if}}\n\n      {{#if summary.village.petitions}}\n      <h5 class="nc-sub" style="margin:14px 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Pending petitions ({{summary.village.petitions.length}})</h5>\n      {{#each summary.village.petitions}}\n      <div style="display:flex;gap:6px;align-items:center;padding:2px 0;">\n        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>\n        <button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/petitions/{{id}}/approve">\u2713</button>\n        <button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/petitions/{{id}}/deny">\u2717</button>\n      </div>\n      {{/each}}\n      {{/if}}\n\n      <div style="margin-top:10px;display:flex;gap:6px;flex-wrap:wrap;">\n        {{#ifeq summary.village.hosted true}}{{else}}<button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/host" data-body=\'{"hosted":true}\'>Host village</button>{{/ifeq}}\n        {{#ifeq summary.village.hosted true}}<button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/host" data-body=\'{"hosted":false}\'>Unhost village</button>{{/ifeq}}\n        <button type="button" class="village-btn" data-prompt="Invite village member by email:" data-prompt-field="email" data-post="/admin/remote/nodes/{{node}}/proxy/village/invite">Invite</button>\n        <button type="button" class="village-btn" data-confirm="Reset the village geomap?" data-post="/admin/remote/nodes/{{node}}/proxy/village/reset" data-body=\'{"confirm":"reset-geomap"}\'>Reset geomap</button>\n        <button type="button" class="village-btn" data-confirm="Reseed the village world?" data-post="/admin/remote/nodes/{{node}}/proxy/village/reseed" data-body=\'{"confirm":"reseed-world"}\'>Reseed world</button>\n      </div>\n      {{else}}\n      <p style="opacity:0.6;">No village data on this node.</p>\n      {{/if}}\n    </div>\n\n    <div data-tab-pane="users" style="display:none;">\n      <div style="display:flex;gap:8px;margin-bottom:10px;align-items:center;">\n        <input data-set="uq" data-refresh placeholder="Search users\u2026" style="flex:1;max-width:280px;padding:5px 9px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n        <span style="font-size:0.78rem;opacity:0.65;">{{users.total}} user(s)</span>\n      </div>\n      {{#each users.data}}\n        <div class="nc-user" style="display:flex;align-items:center;gap:10px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);flex-wrap:wrap;">\n          <div style="flex:1;min-width:180px;">\n            <strong style="font-size:0.88rem;">{{name}}</strong>\n            <span style="opacity:0.65;font-size:0.8rem;"> \xb7 {{email}}</span>\n          </div>\n          <span style="font-size:0.75rem;opacity:0.6;">{{role}}</span>\n          <select data-method="PUT" data-change-post="/admin/remote/nodes/{{node}}/proxy/users/{{id}}/role" data-change-field="role" style="padding:3px 6px;font-size:0.75rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n            {{#each role_options}}<option value="{{value}}"{{#ifeq selected true}} selected{{/ifeq}}>{{value}}</option>{{/each}}\n          </select>\n        </div>\n      {{else}}<p style="opacity:0.6;">No users.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="messages" style="display:none;">\n      <select data-set="mstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n        <option value="new">New</option>\n        <option value="read">Read</option>\n        <option value="archived">Archived</option>\n        <option value="">All</option>\n      </select>\n      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">{{messages.total}} message(s)</p>\n      {{#each messages.data}}\n        <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n          <div style="display:flex;justify-content:space-between;gap:8px;">\n            <strong>{{name}} &lt;{{email}}&gt;</strong>\n            <span>{{subject}}</span>\n          </div>\n          <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>\n          <div style="display:flex;gap:6px;flex-wrap:wrap;">\n            {{#ifeq status new}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"read"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark read</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"archived"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}\n            {{#ifeq status read}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"new"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark new</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"archived"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}\n            {{#ifeq status archived}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"new"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark new</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"read"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark read</button>{{/ifeq}}\n          </div>\n        </div>\n      {{else}}<p style="opacity:0.6;">No messages.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="comments" style="display:none;">\n      <select data-set="cstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n        <option value="pending">Pending</option>\n        <option value="approved">Approved</option>\n        <option value="rejected">Rejected</option>\n        <option value="spam">Spam</option>\n        <option value="">All</option>\n      </select>\n      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">{{comments.total}} comment(s)</p>\n      {{#each comments.data}}\n        <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n          <div style="display:flex;justify-content:space-between;gap:8px;">\n            <strong>{{author_name}} on {{collection}}/{{slug}}</strong>\n            <span style="font-size:0.78rem;opacity:0.65;">{{date_label}}</span>\n          </div>\n          <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>\n          <div style="display:flex;gap:6px;flex-wrap:wrap;">\n            {{#ifeq status approved}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"approved"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}/status">Approve</button>{{/ifeq}}\n            {{#ifeq status rejected}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"rejected"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}/status">Reject</button>{{/ifeq}}\n            {{#ifeq status spam}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"spam"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}/status">Spam</button>{{/ifeq}}\n            <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}" data-confirm="Delete this comment?">Delete</button>\n          </div>\n        </div>\n      {{else}}<p style="opacity:0.6;">No comments.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="subs" style="display:none;">\n      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">{{subs.subscribers.length}} subscriber(s)</p>\n      {{#each subs.subscribers}}\n        <div style="display:flex;justify-content:space-between;gap:8px;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.85rem;">\n          <span><strong>{{name}}</strong> <span style="opacity:0.65;">&lt;{{email}}&gt;</span></span>\n          <span style="opacity:0.6;font-size:0.78rem;">{{date_label}}{{#if source}} \xb7 {{source}}{{/if}}</span>\n        </div>\n      {{else}}<p style="opacity:0.6;">No subscribers yet.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="reports" style="display:none;">\n      <div style="display:flex;align-items:center;gap:8px;margin-bottom:10px;">\n        <strong style="font-size:0.85rem;">Social Reports</strong>\n        {{#if reports.open_count}}<span style="background:#c0392b;color:#fff;border-radius:999px;padding:1px 9px;font-size:0.72rem;font-weight:600;">{{reports.open_count}} open</span>{{/if}}\n        <select data-set="rall" data-refresh style="margin-left:auto;padding:4px 8px;font-size:0.78rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <option value="">Open only</option>\n          <option value="1">All reports</option>\n        </select>\n      </div>\n      {{#each reports.reports}}\n        <div class="nc-report" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:12px 14px;margin-bottom:10px;{{#if reviewed}}opacity:0.65;{{/if}}">\n          <div style="display:flex;align-items:flex-start;justify-content:space-between;gap:10px;">\n            <div style="min-width:0;">\n              <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">\n                {{#if reason}}<span style="font-size:0.72rem;font-weight:600;text-transform:uppercase;letter-spacing:0.04em;background:rgba(192,57,43,0.12);color:#d0604f;border-radius:5px;padding:2px 7px;">{{reason}}</span>{{/if}}\n                {{#if reviewed}}<span style="font-size:0.72rem;opacity:0.7;">reviewed</span>{{/if}}\n                {{#if post_deleted}}<span style="font-size:0.72rem;opacity:0.7;">post deleted</span>{{/if}}\n              </div>\n              <div style="margin-top:6px;font-size:0.8rem;opacity:0.85;">post by <strong>{{author_name}}</strong> \xb7 reported by {{reporter_name}} \xb7 {{date_label}}</div>\n            </div>\n            <div style="flex-shrink:0;">\n              {{#ifeq reviewed false}}<button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/remote/nodes/{{node}}/proxy/social/admin/reports/{{id}}/resolve" data-confirm="Mark this report as reviewed?">Resolve</button>{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/remote/nodes/{{node}}/proxy/social/admin/reports/{{id}}/reopen">Reopen</button>{{/ifeq}}\n            </div>\n          </div>\n          {{#if post_excerpt}}<p style="margin:8px 0 0;white-space:pre-wrap;line-height:1.45;opacity:0.9;">{{post_excerpt}}</p>{{/if}}\n        </div>\n      {{else}}<p style="opacity:0.6;">No open reports.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="diag" style="display:none;">\n      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">ran {{diag.ran_at}} \xb7 {{diag.node}}</p>\n      {{#each diag.checks}}\n        <div style="display:flex;gap:8px;align-items:baseline;padding:5px 0;border-bottom:1px solid rgba(128,128,128,0.12);font-size:0.82rem;">\n          <span style="font-weight:700;min-width:16px;">{{#ifeq status pass}}\u2713{{else}}\u2717{{/ifeq}}</span>\n          <span style="min-width:170px;"><strong>{{name}}</strong></span>\n          <span style="opacity:0.75;">{{detail}}</span>\n        </div>\n      {{else}}<p style="opacity:0.6;">No diagnostics.</p>{{/each}}\n    </div>\n\n  </div>\n</div>\n','<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">\n  <button type="button" class="tab-button active" data-tab="pending">Pending</button>\n  <button type="button" class="tab-button" data-tab="provisioned">Provisioned</button>\n  <button type="button" class="tab-button" data-tab="rejected">Rejected</button>\n  <button type="button" class="tab-button" data-tab="all">All</button>\n</div>\n\n<div data-tab-pane="pending">\n  {{#each pending.data}}\n  <div class="content-item" style="margin-bottom:10px;">\n    <div class="content-item-title">{{business_name}} \xb7 {{website_type}}</div>\n    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; \xb7 status: {{status}}</div>\n    {{#if requested_config}}\n    <div class="content-item-meta">\n      {{#each requested_config.pages}}<span class="wr-tag">{{this}}</span> {{/each}}\n      {{#each requested_config.features}}<span class="wr-tag">{{this}}</span> {{/each}}\n      {{#if requested_config.plan}}plan: {{requested_config.plan}}{{/if}}\n    </div>\n    {{/if}}\n    {{#if website.domain}}<div class="content-item-meta">Provisioned: {{website.domain}} ({{website.status}})</div>{{/if}}\n    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}\n    <div style="display:flex;gap:8px;margin-top:8px;">\n      <button type="button" class="btn-primary btn-small"\n        data-method="PUT" data-post="/admin/website-requests/{{id}}/approve"\n        data-prompt="Domain for the provisioned site:"\n        data-prompt-field="domain">\u2714 Approve</button>\n      <button type="button" class="btn-danger btn-small"\n        data-method="PUT" data-post="/admin/website-requests/{{id}}/reject"\n        data-prompt="Reason for rejection (optional):"\n        data-prompt-field="notes">\u2716 Reject</button>\n    </div>\n  </div>\n  {{else}}\n  <div class="content-item-meta">No pending requests.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="provisioned" style="display:none;">\n  {{#each provisioned.data}}\n  <div class="content-item" style="margin-bottom:10px;">\n    <div class="content-item-title">{{business_name}} \xb7 {{website_type}}</div>\n    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; \xb7 status: {{status}}</div>\n    {{#if website.domain}}<div class="content-item-meta">Provisioned: {{website.domain}} ({{website.status}})</div>{{/if}}\n    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}\n  </div>\n  {{else}}\n  <div class="content-item-meta">No provisioned requests.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="rejected" style="display:none;">\n  {{#each rejected.data}}\n  <div class="content-item" style="margin-bottom:10px;">\n    <div class="content-item-title">{{business_name}} \xb7 {{website_type}}</div>\n    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; \xb7 status: {{status}}</div>\n    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}\n  </div>\n  {{else}}\n  <div class="content-item-meta">No rejected requests.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="all" style="display:none;">\n  {{#each all.data}}\n  <div class="content-item" style="margin-bottom:10px;">\n    <div class="content-item-title">{{business_name}} \xb7 {{website_type}}</div>\n    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; \xb7 status: {{status}}</div>\n    {{#if website.domain}}<div class="content-item-meta">Provisioned: {{website.domain}} ({{website.status}})</div>{{/if}}\n    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}\n  </div>\n  {{else}}\n  <div class="content-item-meta">No requests yet.</div>\n  {{/each}}\n</div>\n','<div class="ws-wrap" style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div class="ws-tabs" style="display:flex;gap:4px;padding:12px 16px 0;flex-wrap:wrap;">\n    <button type="button" class="tab-button active" data-tab="sites">Websites</button>\n    <button type="button" class="tab-button" data-tab="plans">Plans</button>\n  </div>\n  <div class="ws-body" style="flex:1;overflow-y:auto;padding:12px 16px;">\n\n    <div data-tab-pane="sites">\n      <div style="display:flex;gap:8px;margin-bottom:12px;align-items:center;flex-wrap:wrap;">\n        <input data-set="wq" data-refresh placeholder="Search domain or title\u2026" style="flex:1;min-width:160px;max-width:260px;padding:5px 9px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n        <select data-set="wstatus" data-refresh style="padding:5px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <option value="">All statuses</option>\n          <option value="active">Active</option>\n          <option value="inactive">Inactive</option>\n          <option value="pending">Pending</option>\n        </select>\n        <span style="font-size:0.78rem;opacity:0.65;">{{sites.total}} site(s)</span>\n      </div>\n\n      <details class="ws-new" style="margin-bottom:14px;border:1px solid var(--border,rgba(128,128,128,0.25));border-radius:10px;padding:10px 14px;">\n        <summary style="cursor:pointer;font-weight:600;font-size:0.88rem;">+ New website</summary>\n        <form data-form style="display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:8px;margin-top:12px;">\n          <input name="domain" required placeholder="domain.com" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="title" required placeholder="Site title" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <select name="template" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n            {{#each templates.templates}}<option value="{{type}}">{{label}}</option>{{/each}}\n          </select>\n          <select name="user_schema" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n            <option value="single">Single user</option>\n            <option value="team">Team</option>\n            <option value="company">Company</option>\n          </select>\n          <select name="plan_id" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n            <option value="">No plan</option>\n            {{#each plans.plans}}<option value="{{id}}">{{name}} \u2014 {{price_cents}}\xa2</option>{{/each}}\n          </select>\n          <input name="description" placeholder="Description (optional)" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <div style="grid-column:1/-1;"><button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/websites" data-collect data-confirm="Create this website?">Create website</button></div>\n        </form>\n      </details>\n\n      {{#each sites.data}}\n        <div class="ws-site" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:12px 14px;margin-bottom:10px;">\n          <div style="display:flex;align-items:flex-start;justify-content:space-between;gap:10px;flex-wrap:wrap;">\n            <div style="min-width:0;">\n              <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">\n                <strong style="font-size:0.92rem;">{{title}}</strong>\n                <span style="font-size:0.75rem;font-family:monospace;opacity:0.7;">{{domain}}</span>\n                <span style="font-size:0.72rem;border-radius:999px;padding:1px 9px;{{#ifeq status active}}background:rgba(80,160,80,0.15);{{else}}background:rgba(160,120,40,0.15);{{/ifeq}}">{{status}}</span>\n              </div>\n              <div style="margin-top:4px;font-size:0.78rem;opacity:0.7;">\n                {{user_schema}} schema{{#if plan.name}} \xb7 plan: {{plan.name}}{{/if}}{{#if owner.name}} \xb7 owner: {{owner.name}}{{/if}} \xb7 {{config_path}}\n              </div>\n            </div>\n            <div style="display:flex;gap:6px;flex-shrink:0;flex-wrap:wrap;">\n              <button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/websites/{{id}}/export" data-confirm="Queue a site export?">Export</button>\n              {{#ifeq status active}}\n                <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"inactive"}\' data-post="/admin/websites/{{id}}" data-confirm="Deactivate this website?">Deactivate</button>\n              {{else}}\n                <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"active"}\' data-post="/admin/websites/{{id}}">Activate</button>\n              {{/ifeq}}\n            </div>\n          </div>\n        </div>\n      {{else}}<p style="opacity:0.6;">No websites match.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="plans" style="display:none;">\n      <details class="ws-newplan" style="margin-bottom:14px;border:1px solid var(--border,rgba(128,128,128,0.25));border-radius:10px;padding:10px 14px;">\n        <summary style="cursor:pointer;font-weight:600;font-size:0.88rem;">+ New plan</summary>\n        <form data-form style="display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:8px;margin-top:12px;">\n          <input name="slug" required placeholder="slug" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="name" required placeholder="Plan name" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="price_cents" required type="number" min="0" placeholder="Price (cents)" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="limits[websites]" required type="number" min="0" placeholder="Max websites" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="limits[pages]" required type="number" min="0" placeholder="Max pages" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="limits[storage_mb]" required type="number" min="0" placeholder="Storage MB" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="sort_order" type="number" min="0" placeholder="Sort order" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <div style="grid-column:1/-1;"><button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/plans" data-collect data-confirm="Create this plan?">Create plan</button></div>\n        </form>\n      </details>\n\n      {{#each plans.plans}}\n        <div class="ws-plan" style="display:flex;align-items:center;gap:10px;padding:9px 0;border-bottom:1px solid rgba(128,128,128,0.15);flex-wrap:wrap;">\n          <div style="flex:1;min-width:200px;">\n            <strong style="font-size:0.88rem;">{{name}}</strong>\n            <span style="font-size:0.75rem;font-family:monospace;opacity:0.65;margin-left:6px;">{{slug}}</span>\n          </div>\n          <span style="font-size:0.82rem;">{{price_cents}}\xa2</span>\n          <span style="font-size:0.72rem;border-radius:999px;padding:1px 9px;{{#ifeq is_active true}}background:rgba(80,160,80,0.15);{{else}}background:rgba(160,120,40,0.15);{{/ifeq}}">{{#ifeq is_active true}}active{{else}}inactive{{/ifeq}}</span>\n          <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"is_active":{{#ifeq is_active true}}false{{else}}true{{/ifeq}}}\' data-post="/admin/plans/{{id}}">{{#ifeq is_active true}}Deactivate{{else}}Activate{{/ifeq}}</button>\n        </div>\n      {{else}}<p style="opacity:0.6;">No plans defined \u2014 the public wizard has nothing to sell.</p>{{/each}}\n    </div>\n\n  </div>\n</div>\n','<div class="network-stat">\n  <div class="network-stat-value">{{value}}</div>\n  <div class="network-stat-label">{{label}}</div>\n</div>\n','<div>\n  <label class="office-field">Title <input type="text" data-field="title"></label>\n  <label class="office-field">Kind\n    <select data-field="kind" data-doc-kind>\n      {{#each kinds}}\n      <option value="{{value}}">{{label}}</option>\n      {{/each}}\n    </select>\n  </label>\n  <label class="office-field">Tags <input type="text" data-field="tags"><span class="office-field-hint">Comma-separated \u2014 song, recipe, poem, series\u2026</span></label>\n  <label class="office-field">Assign to <input type="text" data-field="assigned_to"><span class="office-field-hint">Who should pick this up (optional)</span></label>\n  <div data-doc-body></div>\n</div>\n','<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}">\n  <div class="office-row-title">{{title}}</div>\n  <div class="office-row-meta">\n    <span class="office-row-dot" style="background:{{status_color}}"></span>\n    <span class="office-meta-kind">{{kind_label}}</span>\n    <span class="office-meta-sep">\xb7</span>\n    <span class="office-meta-status" style="color:{{status_color}}">{{status_label}}</span>\n  </div>\n  {{#if tags}}<div class="office-row-tags">{{tags}}</div>{{/if}}\n</button>\n','<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}{{#if pinned}} office-row-pin{{/if}}" data-action="note-open" data-slug="{{slug}}">\n  <div class="office-row-title office-row-title--ellipsis">{{pin}}{{label}}</div>\n  <div class="office-row-time">{{updated}}</div>\n</button>\n','<div class="office-line-row{{#if done}} office-line-row--done{{/if}}">\n  <input type="checkbox" data-action="task-toggle" data-slug="{{slug}}"{{#if done}} checked{{/if}}>\n  <span class="office-line-label{{#if done}} office-line-label--done{{/if}}">{{text}}</span>\n  {{#if due}}<span class="office-due{{#if due_overdue}} office-due--overdue{{else}}{{#if due_today}} office-due--today{{/if}}{{/if}}">{{due_label}}</span>{{/if}}\n  {{#if list}}<span class="office-chip">{{list}}</span>{{/if}}\n  <span class="office-row-actions"><button type="button" class="trellis-btn trellis-btn-sm office-btn-danger-ghost" data-action="task-del" data-slug="{{slug}}">\u2715</button></span>\n</div>\n','<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}">\n  <div class="office-row-title office-row-title--ellipsis">{{title}}</div>\n  <div class="office-row-sub">{{subtitle}}</div>\n</button>\n','<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}" data-action="{{action}}" data-slug="{{slug}}">\n  <div class="office-row-title office-row-title--ellipsis">{{title}}</div>\n  <div class="office-row-sub">{{subtitle}}</div>\n</button>\n','<div class="office-line-row office-line-row--boxed">\n  <span class="office-status-chip{{#ifeq status shipped}} office-status-chip--muted{{/ifeq}}">{{status}}</span>\n  <span class="office-order-label{{#ifeq status shipped}} office-order-label--shipped{{/ifeq}}">{{label}}</span>\n  {{#if packed_stamp}}<span class="office-stamp">packed by {{packed_by_name}}</span>{{/if}}\n  {{#if shipped_stamp}}<span class="office-stamp">shipped by {{shipped_by_name}}</span>{{/if}}\n  {{#each actions}}<button type="button" class="trellis-btn trellis-btn-sm office-action{{#if primary}} office-action--primary{{else}} office-action--ghost{{/if}}" data-order-action="{{to}}">{{label}}</button>{{/each}}\n  {{#if can_delete}}<button type="button" class="trellis-btn trellis-btn-sm office-icon-danger" data-order-del title="Remove order">\u2715</button>{{/if}}\n</div>\n','<div class="office-line-row office-line-row--boxed">\n  <span class="office-slot-when">{{when}}</span>\n  <span class="office-slot-counts">{{counts}}</span>\n  {{#each votes}}<button type="button" class="trellis-btn trellis-btn-sm office-action{{#if active}} office-action--active{{else}} office-action--ghost{{/if}}" data-slot-vote="{{value}}">{{label}}</button>{{/each}}\n  <button type="button" class="trellis-btn trellis-btn-sm office-action office-action--pick" data-slot-pick title="Schedule the meeting for this time">Pick</button>\n</div>\n','<div class="office-line-row office-line-row--flat">\n  <span class="office-ledger-date">{{date}}</span>\n  <span class="office-ledger-kind">{{kind_label}}</span>\n  {{#if flag}}<span class="office-ledger-flag">{{flag}}</span>{{/if}}\n  <span class="office-ledger-desc">{{desc}}</span>\n  {{#if note}}<span class="office-ledger-note">\xb7 {{note}}</span>{{/if}}\n  {{#if amount}}<span class="office-ledger-amount{{#if neg}} office-ledger-amount--neg{{/if}}">{{amount}}</span>{{/if}}\n  <span class="office-ledger-bal">bal {{balance}}</span>\n  <span class="office-ledger-by">{{created_by}}</span>\n  {{#if can_moderate}}<button type="button" class="trellis-btn trellis-btn-sm office-icon-ghost" data-ledger-edit data-slug="{{slug}}" title="Edit entry">\u270e</button>\n  <button type="button" class="trellis-btn trellis-btn-sm office-icon-danger" data-ledger-del data-slug="{{slug}}">\u2715</button>{{/if}}\n</div>\n','<div class="office-line-row office-line-row--flat">\n  <div class="office-sub-main">\n    <div class="office-sub-name{{#if lapsed}} office-sub-name--lapsed{{/if}}">{{name}}</div>\n    <div class="office-sub-meta">{{meta}}</div>\n  </div>\n  {{#if can_moderate}}<button type="button" class="trellis-btn trellis-btn-sm office-icon-ghost" data-sub-edit data-slug="{{slug}}" title="Edit subscriber">\u270e</button>\n  <button type="button" class="trellis-btn trellis-btn-sm office-icon-danger" data-sub-del data-slug="{{slug}}">\u2715</button>{{/if}}\n</div>\n','<button type="button" class="office-conv-row{{#if active}} office-conv-row-active{{/if}}">\n  <span class="office-conv-ava">{{{avatars}}}</span>\n  <span class="office-conv-body">\n    <span class="office-conv-top"><span class="office-conv-title">{{title}}</span><span class="office-conv-meta">{{#if time}}<span class="office-conv-time">{{time}}</span>{{/if}}{{#if unread}}<span class="office-conv-unread">{{unread}}</span>{{/if}}</span></span>\n    {{#if preview}}<span class="office-conv-preview">{{preview}}</span>{{/if}}\n  </span>\n</button>\n','<div class="office-form">\n  <h3 class="office-form-title">New meeting</h3>\n  <input type="text" class="office-form-input" data-field="title" placeholder="Meeting title (e.g. Weekly sync)">\n  <div class="office-form-label">Proposed times \u2014 members vote yes / maybe / no:</div>\n  <div class="office-form-slots" data-slot-rows></div>\n  <button type="button" class="trellis-btn trellis-btn-sm office-form-slot-add" data-add-slot>+ Add a time</button>\n  <div class="office-form-label">\u2014or schedule for an exact time (no poll):</div>\n  <input type="datetime-local" data-field="exact">\n  <p class="office-form-hint">If an exact time is set it wins; otherwise the meeting opens as a poll over the proposed times.</p>\n  <button type="button" class="trellis-btn office-btn-primary" data-submit>Create meeting</button>\n</div>\n','<div class="office-form-slot-row"><input type="datetime-local"><button type="button" class="trellis-btn trellis-btn-sm office-icon-danger" data-slot-rm>\u2715</button></div>\n','<div class="office-form">\n  <h3 class="office-form-title">New event</h3>\n  <input type="text" data-field="title" placeholder="Title (e.g. Winter benefit concert)">\n  <input type="date" data-field="date" placeholder="Date">\n  <div class="office-form-time-row">\n    <input type="time" data-field="start" placeholder="Start">\n    <input type="time" data-field="end" placeholder="End">\n  </div>\n  <select data-field="venue"></select>\n  <div data-venue-add></div>\n  <input type="text" data-field="location" placeholder="Location detail (room, address\u2026)">\n  <input type="number" data-field="expected" placeholder="Expected income ($ \u2014 fundraising events)">\n  <div class="office-form-label" style="margin:0.4rem 0 0.35rem;">Notes</div>\n  <div data-notes></div>\n  <button type="button" class="trellis-btn office-btn-primary office-form-submit" data-submit>Create event</button>\n</div>\n','<div class="office-form office-form--wide">\n  <h3 class="office-form-title">New shipment batch</h3>\n  <input type="text" class="office-form-input" data-field="title" placeholder="Title (e.g. Issue 12 mailing)">\n  <div class="office-form-label">Orders \u2014 one per line (name + address, or whatever identifies the package):</div>\n  <textarea class="office-form-orders" data-field="orders" placeholder="Jane D. \u2014 12 Pine St&#10;Bob R. \u2014 44 Oak Ave"></textarea>\n  <label class="office-form-check"><input type="checkbox" data-field="include-subs"> <span>Also enroll all active subscribers as orders</span></label>\n  <div class="office-form-label office-form-label--gap">Consumables used per package (packing auto-logs these to the ledger):</div>\n  <div class="office-form-slots" data-cons-rows></div>\n  <datalist id="ship-consumables" data-cons-datalist></datalist>\n  <button type="button" class="trellis-btn trellis-btn-sm office-form-add-gap" data-add-cons>+ Consumable</button>\n  <button type="button" class="trellis-btn office-btn-primary office-form-submit" data-submit>Create shipment</button>\n</div>\n','<div class="office-form-slot-row">\n  <input type="text" class="office-form-cons-item" data-cons-item placeholder="Item" list="ship-consumables">\n  <input type="number" step="any" min="0" class="office-form-cons-qty" data-cons-qty value="1">\n  <input type="text" class="office-form-cons-unit" data-cons-unit placeholder="unit" value="count">\n  <button type="button" class="trellis-btn trellis-btn-sm office-icon-danger" data-cons-rm>\u2715</button>\n</div>\n','<div>\n  <div class="office-form-title-sm" data-form-title>Add subscriber</div>\n  <div class="office-field"><div class="office-field-label">Name</div><input type="text" data-field="name" placeholder="Full name *"></div>\n  <div class="office-field"><div class="office-field-label">Email</div><input type="email" data-field="email" placeholder="Email (optional)"></div>\n  <div class="office-field"><div class="office-field-label">Address</div><input type="text" data-field="addr1" placeholder="Street address"></div>\n  <div class="office-field"><input type="text" data-field="addr2" placeholder="Apt / line 2"></div>\n  <div class="office-field"><div class="office-field-label">City / State / Zip</div>\n    <div class="office-form-addr-row">\n      <input type="text" data-field="city" placeholder="City" class="office-sub-city">\n      <input type="text" data-field="state" placeholder="ST" class="office-sub-state">\n      <input type="text" data-field="zip" placeholder="Zip" class="office-sub-zip">\n    </div>\n  </div>\n  <div class="office-field"><div class="office-field-label">Subscription</div><select data-field="status"></select></div>\n  <div class="office-field"><div class="office-field-label">Member since</div><input type="date" data-field="since"></div>\n  <div class="office-field"><div class="office-field-label office-field-label--row">Subscription term <span data-term-help></span></div><select data-field="term"></select></div>\n  <div class="office-field"><div class="office-field-label">Sub ends (blank = ongoing)</div><input type="date" data-field="expires"></div>\n  <div class="office-field office-field--last"><div class="office-field-label">Note</div><input type="text" data-field="note" placeholder="Note (optional)"></div>\n  <div class="office-form-actions" data-actions></div>\n</div>\n','<div class="office-form-fields">\n  <div class="office-form-title-sm" data-form-title>Record entry</div>\n  <select data-field="kind"></select>\n  <div data-money-wrap>\n    <input type="number" min="0" step="0.01" placeholder="Amount ($)" data-field="amount">\n    <input type="text" placeholder="Category (e.g. subscriptions, printing)" data-field="category">\n  </div>\n  <select data-field="flag" style="display:none"></select>\n  <select data-field="subscriber" style="display:none" title="Link this payment to a subscriber \u2014 updates their status"></select>\n  <div data-inv-wrap style="display:none">\n    <input type="text" placeholder="Item (e.g. Envelopes, Stamps)" data-field="item">\n    <div class="office-form-addr-row">\n      <input type="number" step="any" placeholder="Qty" data-field="qty" class="office-ledger-qty">\n      <input type="text" placeholder="Unit (count, sheet\u2026)" data-field="unit" class="office-ledger-unit">\n    </div>\n  </div>\n  <input type="text" placeholder="Note (optional)" data-field="note">\n  <input type="date" data-field="date">\n  <div class="office-form-actions office-form-actions--tight" data-actions></div>\n</div>\n','<div class="office-form">\n  <h3 class="office-form-title" data-form-title>New venue</h3>\n  <input type="text" data-field="name" placeholder="Name (e.g. The Rusty Nail)">\n  <input type="text" data-field="location" placeholder="Location / town">\n  <input type="text" data-field="address" placeholder="Street address">\n  <input type="text" data-field="contact_name" placeholder="Contact name">\n  <input type="email" data-field="contact_email" placeholder="Contact email">\n  <input type="text" data-field="contact_phone" placeholder="Contact phone">\n  <input type="number" data-field="capacity" placeholder="Capacity">\n  <div class="office-amen-row">\n    <label class="office-amen"><input type="checkbox" data-amen="has_bar"> Bar</label>\n    <label class="office-amen"><input type="checkbox" data-amen="has_kitchen"> Kitchen</label>\n    <label class="office-amen"><input type="checkbox" data-amen="has_stage"> Stage</label>\n    <label class="office-amen"><input type="checkbox" data-amen="has_pa"> PA / sound</label>\n  </div>\n  <input type="text" data-field="website" placeholder="Website">\n  <textarea rows="3" data-field="social_media" placeholder="One URL per line"></textarea>\n  <div class="office-img-row"><input type="text" data-field="floor_plan" placeholder="Floor plan image URL"><button type="button" class="trellis-btn trellis-btn-sm office-img-upload" data-upload-single="floor_plan">Upload</button></div>\n  <div class="office-img-row"><input type="text" data-field="cover_image" placeholder="Cover image URL"><button type="button" class="trellis-btn trellis-btn-sm office-img-upload" data-upload-single="cover_image">Upload</button></div>\n  <textarea rows="3" data-field="interior_images" placeholder="One image URL per line"></textarea>\n  <button type="button" class="trellis-btn trellis-btn-sm office-btn-ghost office-form-add-gap" data-upload-interiors>Upload images</button>\n  <input type="text" data-field="notes" placeholder="Notes">\n  <input type="text" data-field="setup_notes" placeholder="Load-in / setup notes">\n  <input type="text" data-field="accessibility_notes" placeholder="Accessibility notes">\n  <button type="button" class="trellis-btn office-btn-primary office-form-submit" data-submit>Create venue</button>\n</div>\n','<div class="office-form">\n  <h3 class="office-form-title">New project</h3>\n  <input type="text" data-field="title" placeholder="Title (e.g. Issue 12 coverage)">\n  <div class="office-form-time-row">\n    <input type="text" data-field="series" placeholder="Series (optional, e.g. Monthly issues)">\n    <input type="date" data-field="due">\n  </div>\n  <div class="office-form-label" style="margin:0.4rem 0 0.35rem;">Notes</div>\n  <div data-notes></div>\n  <button type="button" class="trellis-btn office-btn-primary office-form-submit" data-submit>Create project</button>\n</div>\n','<div class="office-chat-msg">\n  <div class="office-chat-meta">\n    <span class="office-chat-sender{{#if mine}} office-chat-sender--mine{{/if}}">{{sender}}</span>\n    <span class="office-chat-time">{{time}}</span>\n    <button type="button" class="trellis-btn trellis-btn-sm office-chat-act" data-msg-reply title="Reply">\u21a9</button>\n    <button type="button" class="trellis-btn trellis-btn-sm office-chat-act" data-msg-react title="React">\u263a</button>\n  </div>\n  {{#if reply_quote}}<div class="office-chat-quote">{{reply_quote}}</div>{{/if}}\n  <div data-msg-extra></div>\n  {{#if body}}<div class="office-chat-bubble{{#if mine}} office-chat-bubble--mine{{/if}}">{{body}}</div>{{/if}}\n  {{#if has_reactions}}<div class="office-chat-reactions">{{#each reactions}}<button type="button" class="office-chat-reaction{{#if mine_rx}} office-chat-reaction--mine{{/if}}" data-react-emoji="{{emoji}}" title="Toggle reaction">{{label}}</button>{{/each}}</div>{{/if}}\n</div>\n','<div class="office-assembly-row" data-sort-item="{{doc_slug}}">\n  <span class="office-assembly-index">{{index}}</span>\n  <span class="office-assembly-title">{{title}}</span>\n  <button type="button" class="trellis-btn trellis-btn-sm office-assembly-btn" data-asm-move="-1" title="Move up">\u2191</button>\n  <button type="button" class="trellis-btn trellis-btn-sm office-assembly-btn" data-asm-move="1" title="Move down">\u2193</button>\n  <button type="button" class="trellis-btn trellis-btn-sm office-assembly-btn office-assembly-btn--danger" data-asm-remove title="Remove from issue">\u2715</button>\n</div>\n','<div class="office-poll-card">\n  <div class="office-poll-question">{{question}}</div>\n  {{#each options}}<button type="button" class="trellis-btn trellis-btn-sm office-poll-opt{{#if voted}} office-poll-opt--voted{{/if}}" data-poll-opt="{{id}}">{{label}}  \xb7  {{votes}}</button>{{/each}}\n</div>\n','<div class="office-call-overlay">\n  <div class="office-call-card">\n    <h2 class="office-call-title">Video calls</h2>\n    <p class="office-call-sub">Small-group calls run peer-to-peer between board members \u2014 nothing is recorded or routed through the server.</p>\n    <div data-call-rooms></div>\n    <div class="office-call-bar">\n      <button type="button" class="trellis-btn office-btn-modal" data-call-new>Start a call</button>\n      <button type="button" class="trellis-btn office-btn-modal office-muted" data-call-close>Close</button>\n    </div>\n  </div>\n</div>\n','<div class="office-call-room-row">\n  <span class="office-call-room-name">{{label}}</span>\n  <button type="button" class="trellis-btn trellis-btn-sm office-btn-compact" data-call-join data-call-slug="{{slug}}">Join</button>\n</div>\n','<div class="social-post bulletin-post{{#if dimmed}} bulletin-status-{{status}}{{/if}}">\n  <div class="social-post-head">\n    <a class="social-user-chip" href="/social/profile?id={{author_id}}"><span class="social-avatar">{{author_initial}}</span><span class="social-user-chip-text"><span class="social-user-chip-name">{{author_name}}</span></span></a>\n    <span class="social-kind-badge">{{category_label}}</span>\n    {{#if status_badge}}<span class="social-kind-badge">{{status_label}}</span>{{/if}}\n    {{#if org_name}}<span class="social-degree">{{org_name}}</span>{{/if}}\n    {{#if origin}}<span class="social-degree">via {{origin}}</span>{{/if}}\n    {{#if location}}<span class="social-degree">{{location}}</span>{{/if}}\n    <span class="social-post-when">{{when}}</span>\n  </div>\n  <p class="social-post-body">{{body}}</p>\n  {{#if meta}}<p class="bulletin-meta">{{meta}}</p>{{/if}}\n  {{#if has_actions}}<div class="social-post-actions">\n    {{#if can_claim}}<button type="button" class="social-btn social-btn-small social-btn-primary" data-action="bulletin-claim" data-id="{{id}}">Claim</button>{{/if}}\n    {{#if can_edit}}<button type="button" class="social-btn social-btn-small" data-action="bulletin-edit" data-id="{{id}}">Edit</button>\n    <button type="button" class="social-btn social-btn-small social-btn-resolve" data-action="bulletin-resolve" data-id="{{id}}">Resolve</button>\n    <button type="button" class="social-btn social-btn-small" data-action="bulletin-pause" data-id="{{id}}">Pause</button>{{/if}}\n    {{#if can_moderate}}<button type="button" class="social-btn social-btn-small social-btn-danger" data-action="bulletin-remove" data-id="{{id}}">Remove</button>{{/if}}\n    {{#if can_report}}<button type="button" class="social-btn social-btn-small" data-action="bulletin-report" data-id="{{id}}">Report</button>{{/if}}\n  </div>{{/if}}\n</div>\n'],t.w)
B.bE={KeyA:0,KeyB:1,KeyC:2,KeyD:3,KeyE:4,KeyF:5,KeyG:6,KeyH:7,KeyI:8,KeyJ:9,KeyK:10,KeyL:11,KeyM:12,KeyN:13,KeyO:14,KeyP:15,KeyQ:16,KeyR:17,KeyS:18,KeyT:19,KeyU:20,KeyV:21,KeyW:22,KeyX:23,KeyY:24,KeyZ:25,Digit1:26,Digit2:27,Digit3:28,Digit4:29,Digit5:30,Digit6:31,Digit7:32,Digit8:33,Digit9:34,Digit0:35,Minus:36,Equal:37,BracketLeft:38,BracketRight:39,Backslash:40,Semicolon:41,Quote:42,Backquote:43,Comma:44,Period:45,Slash:46}
B.a3=new A.ae(B.bE,["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z","1","2","3","4","5","6","7","8","9","0","-","=","[","]","\\",";","'","`",",",".","/"],t.w)
B.bG={overview:0,account:1,notifications:2,sessions:3,messages:4,appointments:5,orders:6,site:7,village:8}
B.bv=new A.ae(B.bG,[A.xB(),A.x_(),A.xF(),A.xJ(),A.xD(),A.xA(),A.xH(),A.xM(),A.xN()],A.a7("ae<b,h(cL,pP?)>"))
B.bF={BU:0,DD:1,FX:2,TP:3,YD:4,ZR:5}
B.bw=new A.ae(B.bF,["MM","DE","FR","TL","YE","CD"],t.w)
B.o=new A.be(0,"iOs")
B.E=new A.be(1,"android")
B.A=new A.be(2,"linux")
B.F=new A.be(3,"windows")
B.q=new A.be(4,"macOs")
B.a6=new A.be(5,"unknown")
B.a8=new A.bf(0,"cancel")
B.G=new A.bf(1,"add")
B.bI=new A.bf(2,"remove")
B.r=new A.bf(3,"hover")
B.bJ=new A.bf(4,"down")
B.B=new A.bf(5,"move")
B.a9=new A.bf(6,"up")
B.H=new A.by(0,"touch")
B.I=new A.by(1,"mouse")
B.aa=new A.by(2,"stylus")
B.bK=new A.by(3,"invertedStylus")
B.J=new A.by(4,"trackpad")
B.ab=new A.by(5,"unknown")
B.K=new A.dN(0,"none")
B.bL=new A.dN(1,"scroll")
B.bM=new A.dN(3,"scale")
B.bN=new A.aG("Village","/village")
B.bO=new A.aG("Social","/social")
B.bP=new A.aG("Home","/")
B.bQ=new A.kB(85,"unknown")
B.ac=new A.dr([B.q,B.A,B.F],A.a7("dr<be>"))
B.by={"canvaskit.js":0}
B.bR=new A.bW(B.by,1,t.M)
B.bH={click:0,keyup:1,keydown:2,mouseup:3,mousedown:4,pointerdown:5,pointerup:6}
B.bS=new A.bW(B.bH,7,t.M)
B.bz={click:0,touchstart:1,touchend:2,pointerdown:3,pointermove:4,pointerup:5}
B.bT=new A.bW(B.bz,6,t.M)
B.bU=new A.b2(null)
B.bV=A.aN("b8")
B.bW=A.aN("eX")
B.bX=A.aN("jk")
B.bY=A.aN("jl")
B.bZ=A.aN("jz")
B.c_=A.aN("jA")
B.c0=A.aN("jB")
B.c1=A.aN("h")
B.c2=A.aN("m")
B.c3=A.aN("l_")
B.c4=A.aN("l0")
B.c5=A.aN("l1")
B.c6=A.aN("l2")
B.M=new A.l8(!1)
B.c7=new A.dY(0,"undefined")
B.ad=new A.dY(1,"forward")
B.c8=new A.dY(2,"backward")
B.c9=new A.h1(0,"unfocused")
B.ae=new A.h1(1,"focused")})();(function staticFields(){$.mC=null
$.am=A.e4("canvasKit")
$.tK=A.e4("_instance")
$.tM=A.i(t.N,A.a7("I<yi>"))
$.pL=!1
$.qZ=null
$.mB=null
$.rw=0
$.bK=A.c([],t.c)
$.eH=B.W
$.hG=null
$.oE=null
$.pU=!1
$.qV=null
$.qE=0
$.fP=null
$.Z=null
$.qd=null
$.rd=1
$.nb=null
$.lP=null
$.cn=A.c([],t.G)
$.q6=null
$.pJ=null
$.pI=null
$.rB=null
$.rq=null
$.rG=null
$.nh=null
$.nx=null
$.pd=null
$.m6=A.c([],A.a7("o<v<m>?>"))
$.d0=null
$.eI=null
$.eJ=null
$.p5=!1
$.x=B.h
$.qr=""
$.qs=null
$.r2=A.i(t.N,A.a7("I<bz>(b,z<b,b>)"))
$.qk=null
$.B=null
$.rp=A.i(t.m,t.N)
$.kT=A.i(t.N,A.a7("e2"))
$.qi=A.i(t.N,A.a7("O"))
$.uX=function(){var s=t.N
return A.i(s,s)}()})();(function lazyInitializers(){var s=hunkHelpers.lazy,r=hunkHelpers.lazyFinal
s($,"zh","tq",()=>{var q=A.aL().b
q=q==null?null:A.b4(q,"fontFallbackBaseUrl")
return(q==null?"https://fonts.gstatic.com/s/":q)+"roboto/v32/KFOmCnqEu92Fr1Me4GZLCzYlKw.woff2"})
r($,"yg","aO",()=>{var q,p=A.b4(A.b4(A.op(),"window"),"screen")
p=p==null?null:A.b4(p,"width")
if(p==null)p=0
q=A.b4(A.b4(A.op(),"window"),"screen")
q=q==null?null:A.b4(q,"height")
A.uR(p,q==null?0:q)
return new A.ff()})
r($,"yc","pj",()=>A.uA(A.ai(["preventScroll",!0],t.N,t.y)))
r($,"zj","ts",()=>{var q=A.b4(A.b4(A.op(),"window"),"trustedTypes")
q.toString
return A.w3(q,"createPolicy","flutter-engine",{createScriptURL:A.aK(new A.na())})})
r($,"yU","po",()=>8589934852)
r($,"yV","tb",()=>8589934853)
r($,"yW","pp",()=>8589934848)
r($,"yX","tc",()=>8589934849)
r($,"z0","pr",()=>8589934850)
r($,"z1","tf",()=>8589934851)
r($,"yZ","pq",()=>8589934854)
r($,"z_","te",()=>8589934855)
r($,"z5","tj",()=>458978)
r($,"z6","tk",()=>458982)
r($,"zn","pw",()=>458976)
r($,"zo","px",()=>458980)
r($,"z9","tl",()=>458977)
r($,"za","tm",()=>458981)
r($,"z7","ps",()=>458979)
r($,"z8","pt",()=>458983)
r($,"yT","ta",()=>A.c([$.ps(),$.pt()],t.t))
r($,"yY","td",()=>A.ai([$.po(),new A.mZ(),$.tb(),new A.n_(),$.pp(),new A.n0(),$.tc(),new A.n1(),$.pr(),new A.n2(),$.tf(),new A.n3(),$.pq(),new A.n4(),$.te(),new A.n5()],t.S,A.a7("D(aZ)")))
r($,"zq","py",()=>new A.fA(A.i(t.N,A.a7("cj"))))
r($,"yh","ab",()=>A.u3())
r($,"yp","rS",()=>new A.ky())
r($,"yq","rT",()=>new A.f0())
r($,"yr","b6",()=>new A.lL(A.i(t.S,A.a7("cV"))))
r($,"zg","eQ",()=>{A.pb()
A.pb()
A.pb()
return new A.it(new A.iD(),A.i(t.S,A.a7("cQ")))})
r($,"zt","pz",()=>{var q=new A.fo()
q.h8()
return q})
s($,"zs","aX",()=>A.tZ(A.b4(A.b4(A.op(),"window"),"console")))
s($,"yb","rQ",()=>{var q=$.aO(),p=A.cN(!1,t.i)
p=new A.f8(q,q.gjR(),p)
p.em()
return p})
r($,"yS","or",()=>new A.mW().$0())
r($,"y8","rN",()=>A.rA("_$dart_dartClosure"))
r($,"y7","eP",()=>A.rA("_$dart_dartClosure_dartJSInterop"))
r($,"zr","tt",()=>B.h.fo(new A.nE()))
r($,"zi","tr",()=>A.c([new J.fs()],A.a7("o<dQ>")))
r($,"yy","rV",()=>A.bn(A.kZ({
toString:function(){return"$receiver$"}})))
r($,"yz","rW",()=>A.bn(A.kZ({$method$:null,
toString:function(){return"$receiver$"}})))
r($,"yA","rX",()=>A.bn(A.kZ(null)))
r($,"yB","rY",()=>A.bn(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(q){return q.message}}()))
r($,"yE","t0",()=>A.bn(A.kZ(void 0)))
r($,"yF","t1",()=>A.bn(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(q){return q.message}}()))
r($,"yD","t_",()=>A.bn(A.qo(null)))
r($,"yC","rZ",()=>A.bn(function(){try{null.$method$}catch(q){return q.message}}()))
r($,"yH","t3",()=>A.bn(A.qo(void 0)))
r($,"yG","t2",()=>A.bn(function(){try{(void 0).$method$}catch(q){return q.message}}()))
r($,"zd","tp",()=>A.uU(254))
r($,"z2","tg",()=>97)
r($,"zb","tn",()=>65)
r($,"z3","th",()=>122)
r($,"zc","to",()=>90)
r($,"z4","ti",()=>48)
r($,"yJ","pn",()=>A.v3())
r($,"yk","pk",()=>$.tt())
r($,"yQ","t9",()=>A.uy(4096))
r($,"yO","t7",()=>new A.mp().$0())
r($,"yP","t8",()=>new A.mo().$0())
r($,"yK","t4",()=>A.uw(A.r0(A.c([-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-1,-2,-2,-2,-2,-2,62,-2,62,-2,63,52,53,54,55,56,57,58,59,60,61,-2,-2,-2,-1,-2,-2,-2,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,-2,-2,-2,-2,63,-2,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,-2,-2,-2,-2,-2],t.t))))
r($,"yN","t6",()=>A.fR("^[\\-\\.0-9A-Z_a-z~]*$",!1))
r($,"y9","rO",()=>A.fR("^([+-]?\\d{4,6})-?(\\d\\d)-?(\\d\\d)(?:[ T](\\d\\d)(?::?(\\d\\d)(?::?(\\d\\d)(?:[.,](\\d+))?)?)?( ?[zZ]| ?([-+])(\\d\\d)(?::?(\\d\\d))?)?)?$",!1))
r($,"yR","hO",()=>A.eN(B.c2))
r($,"yf","rR",()=>J.tw(B.bx.gaE(A.ux(A.r0(A.c([1],t.t)))),0,null).getInt8(0)===1?B.Q:B.am)
r($,"zl","pv",()=>new A.iB(A.i(t.N,A.a7("ce"))))
r($,"y5","rM",()=>new A.ir())
s($,"zk","N",()=>$.rM())
r($,"ze","pu",()=>A.qm("bind"))
r($,"ya","rP",()=>new A.iS(A.i(t.N,A.a7("+at,met(O,D)"))))
r($,"yd","aC",()=>{var q=new A.fa(),p=A.tH(q.ghQ())
q.a!==$&&A.oq()
q.a=p
return q})
r($,"yv","rU",()=>new A.kG(A.i(A.a7("qn"),t.z)))
r($,"zp","d8",()=>$.rU())
r($,"ym","pl",()=>new A.k1(A.c([],A.a7("o<dD>")),A.cN(!1,A.a7("dD"))))
r($,"yL","t5",()=>A.fR("\\{\\{(\\{)?(.*?)(\\})?\\}\\}",!0))
r($,"zf","d7",()=>A.qm("api"))
r($,"yx","pm",()=>A.cN(!1,t.N))})();(function nativeSupport(){!function(){var s=function(a){var m={}
m[a]=1
return Object.keys(hunkHelpers.convertToFastObject(m))[0]}
v.getIsolateTag=function(a){return s("___dart_"+a+v.isolateTag)}
var r="___dart_isolate_tags_"
var q=Object[r]||(Object[r]=Object.create(null))
var p="_ZxYxX"
for(var o=0;;o++){var n=s(p+"_"+o+"_")
if(!(n in q)){q[n]=1
v.isolateTag=n
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({SharedArrayBuffer:A.cF,ArrayBuffer:A.cE,ArrayBufferView:A.dI,DataView:A.dG,Float32Array:A.fB,Float64Array:A.fC,Int16Array:A.fD,Int32Array:A.fE,Int8Array:A.fF,Uint16Array:A.dJ,Uint32Array:A.fG,Uint8ClampedArray:A.dK,CanvasPixelArray:A.dK,Uint8Array:A.bd})
hunkHelpers.setOrUpdateLeafTags({SharedArrayBuffer:true,ArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.cG.$nativeSuperclassTag="ArrayBufferView"
A.ei.$nativeSuperclassTag="ArrayBufferView"
A.ej.$nativeSuperclassTag="ArrayBufferView"
A.dH.$nativeSuperclassTag="ArrayBufferView"
A.ek.$nativeSuperclassTag="ArrayBufferView"
A.el.$nativeSuperclassTag="ArrayBufferView"
A.ay.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$0=function(){return this()}
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$1$1=function(a){return this(a)}
Function.prototype.$2$0=function(){return this()}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.nz
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()