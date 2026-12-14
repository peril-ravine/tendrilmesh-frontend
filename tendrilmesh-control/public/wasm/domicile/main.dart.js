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
if(a[b]!==s){A.y4(b)}a[b]=r}var q=a[b]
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
np(a){var s,r,q,p,o,n=a[v.dispatchPropertyName]
if(n==null)if($.pd==null){A.xs()
n=a[v.dispatchPropertyName]}if(n!=null){s=n.p
if(!1===s)return n.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return n.i
if(n.e===r)throw A.a(A.qr("Return interceptor for "+A.d(s(a,n))))}q=a.constructor
if(q==null)p=null
else{o=$.lR
if(o==null)o=$.lR=v.getIsolateTag("_$dart_js")
p=q[o]}if(p!=null)return p
p=A.xx(a)
if(p!=null)return p
if(typeof a=="function")return B.aI
s=Object.getPrototypeOf(a)
if(s==null)return B.a7
if(s===Object.prototype)return B.a7
if(typeof q=="function"){o=$.lR
if(o==null)o=$.lR=v.getIsolateTag("_$dart_js")
Object.defineProperty(q,o,{value:B.L,enumerable:false,writable:true,configurable:true})
return B.L}return B.L},
pX(a,b){if(a<0||a>4294967295)throw A.a(A.a5(a,0,4294967295,"length",null))
return J.uj(new Array(a),b)},
ui(a,b){if(a<0)throw A.a(A.aw("Length must be a non-negative integer: "+a,null))
return A.c(new Array(a),b.i("m<0>"))},
uj(a,b){var s=A.c(a,b.i("m<0>"))
s.$flags=1
return s},
pY(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
ul(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.pY(r))break;++b}return b},
um(a,b){var s,r
for(;b>0;b=s){s=b-1
r=a.charCodeAt(s)
if(r!==32&&r!==13&&!J.pY(r))break}return b},
bM(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.cy.prototype
return J.du.prototype}if(typeof a=="string")return J.c2.prototype
if(a==null)return J.dt.prototype
if(typeof a=="boolean")return J.ft.prototype
if(Array.isArray(a))return J.m.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ag.prototype
if(typeof a=="symbol")return J.c4.prototype
if(typeof a=="bigint")return J.c3.prototype
return a}if(a instanceof A.n)return a
return J.np(a)},
at(a){if(typeof a=="string")return J.c2.prototype
if(a==null)return a
if(Array.isArray(a))return J.m.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ag.prototype
if(typeof a=="symbol")return J.c4.prototype
if(typeof a=="bigint")return J.c3.prototype
return a}if(a instanceof A.n)return a
return J.np(a)},
an(a){if(a==null)return a
if(Array.isArray(a))return J.m.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ag.prototype
if(typeof a=="symbol")return J.c4.prototype
if(typeof a=="bigint")return J.c3.prototype
return a}if(a instanceof A.n)return a
return J.np(a)},
xn(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.cy.prototype
return J.du.prototype}if(a==null)return a
if(!(a instanceof A.n))return J.bD.prototype
return a},
rB(a){if(typeof a=="number")return J.cz.prototype
if(a==null)return a
if(!(a instanceof A.n))return J.bD.prototype
return a},
nn(a){if(typeof a=="string")return J.c2.prototype
if(a==null)return a
if(!(a instanceof A.n))return J.bD.prototype
return a},
no(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.ag.prototype
if(typeof a=="symbol")return J.c4.prototype
if(typeof a=="bigint")return J.c3.prototype
return a}if(a instanceof A.n)return a
return J.np(a)},
k(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.bM(a).M(a,b)},
tw(a,b){if(typeof a=="number"&&typeof b=="number")return a>b
return J.rB(a).aJ(a,b)},
a2(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.rE(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.at(a).h(a,b)},
d9(a,b,c){if(typeof b==="number")if((Array.isArray(a)||A.rE(a,a[v.dispatchPropertyName]))&&!(a.$flags&2)&&b>>>0===b&&b<a.length)return a[b]=c
return J.an(a).l(a,b,c)},
pA(a){if(typeof a==="number")return Math.abs(a)
return J.xn(a).eB(a)},
eR(a,b){return J.an(a).v(a,b)},
tx(a,b){return J.nn(a).eE(a,b)},
pB(a){return J.no(a).eF(a)},
ty(a,b,c){return J.no(a).bP(a,b,c)},
ot(a){return J.no(a).eH(a)},
tz(a,b,c){return J.no(a).bQ(a,b,c)},
pC(a,b){return J.at(a).t(a,b)},
hQ(a,b){return J.an(a).N(a,b)},
tA(a,b){return J.an(a).d_(a,b)},
tB(a,b){return J.an(a).I(a,b)},
hR(a){return J.an(a).gT(a)},
av(a){return J.bM(a).gB(a)},
ou(a){return J.at(a).gu(a)},
hS(a){return J.at(a).gF(a)},
ai(a){return J.an(a).gq(a)},
aa(a){return J.at(a).gk(a)},
pD(a){return J.bM(a).gJ(a)},
tC(a,b){return J.nn(a).bZ(a,b)},
ov(a,b,c){return J.an(a).ab(a,b,c)},
pE(a,b,c){return J.an(a).b1(a,b,c)},
tD(a,b){return J.an(a).a6(a,b)},
tE(a,b){return J.at(a).sk(a,b)},
tF(a,b,c,d,e){return J.an(a).U(a,b,c,d,e)},
hT(a,b){return J.an(a).a8(a,b)},
tG(a,b){return J.nn(a).R(a,b)},
tH(a,b){return J.an(a).fq(a,b)},
a3(a){return J.rB(a).bq(a)},
A(a){return J.bM(a).j(a)},
ow(a){return J.nn(a).a3(a)},
tI(a,b){return J.an(a).dh(a,b)},
H:function H(){},
ft:function ft(){},
dt:function dt(){},
dv:function dv(){},
bx:function bx(){},
fL:function fL(){},
bD:function bD(){},
ag:function ag(){},
c3:function c3(){},
c4:function c4(){},
m:function m(a){this.$ti=a},
fs:function fs(){},
jG:function jG(a){this.$ti=a},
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
r1(){var s=A.rw(1,1)
if(A.pR(s,"webgl2")!=null){if($.N().ga_()===B.o)return 1
return 2}if(A.pR(s,"webgl")!=null)return 1
return-1},
ru(){var s=v.G
return s.Intl.v8BreakIterator!=null&&s.Intl.Segmenter!=null},
uU(a){var s=null
if(!("RequiresClientICU" in a))return!1
return A.mx(A.uk(a,"RequiresClientICU",s,s,s,s))},
xm(a){var s,r="chromium/canvaskit.js"
switch(a.a){case 0:s=A.c([],t.s)
if(A.ru())s.push(r)
s.push("canvaskit.js")
break
case 1:s=A.c(["canvaskit.js"],t.s)
break
case 2:s=A.c([r],t.s)
break
case 3:s=A.c(["experimental_webparagraph/canvaskit.js"],t.s)
break
default:s=null}return s},
w5(){var s=A.xm(A.aK().geL())
return new A.aj(s,new A.mF(),A.aV(s).i("aj<1,b>"))},
x8(a,b){return b+a},
hL(){var s=0,r=A.t(t.m),q,p,o,n
var $async$hL=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:o=A
n=A
s=4
return A.i(A.mQ(A.w5()),$async$hL)
case 4:s=3
return A.i(n.d6(b.default({locateFile:A.p3(A.we())}),t.K),$async$hL)
case 3:p=o.ab(b)
if(A.uU(p.ParagraphBuilder)&&!A.ru())throw A.a(A.a8("The CanvasKit variant you are using only works on Chromium browsers. Please use a different CanvasKit variant, or use a Chromium browser."))
q=p
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$hL,r)},
mQ(a){var s=0,r=A.t(t.m),q,p=2,o=[],n,m,l,k,j,i
var $async$mQ=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:m=a.$ti,l=new A.b1(a,a.gk(0),m.i("b1<a4.E>")),m=m.i("a4.E")
case 3:if(!l.m()){s=4
break}k=l.d
n=k==null?m.a(k):k
p=6
s=9
return A.i(A.mP(n),$async$mQ)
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
return A.r($async$mQ,r)},
mP(a){var s=0,r=A.t(t.m),q,p,o
var $async$mP=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:p=v.G
o=p.window.document.baseURI
p=o==null?new p.URL(a):new p.URL(a,o)
s=3
return A.i(A.d6(import(A.xg(p.toString())),t.m),$async$mP)
case 3:q=c
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$mP,r)},
uP(a,b,c){var s=new v.G.window.flutterCanvasKit.Font(c),r=A.kk(A.c([0],t.t))
s.getGlyphBounds(r,null,null)
return new A.cc(b,a,c)},
tN(){var s=A.aK().b
s=s==null?null:s.canvasKitForceMultiSurfaceRasterizer
if((s==null?!1:s)||$.N().ga4()===B.p||$.N().ga4()===B.t)return new A.kf(new A.fJ(new A.ca(A.j(t.m,t.L)),new A.iv(),A.c([],t.cO)),A.j(t.R,t.dT))
return new A.kl(new A.fH(new A.c8(A.j(t.m,t.L)),new A.iw(),A.c([],t.bl)),A.j(t.R,t.bn))},
uE(a,b){var s,r=t.eH,q=A.c([],r)
r=A.c([],r)
s=A.ad(v.G.document,"flt-scene")
a.gZ().dq(s)
return new A.c9(new A.f7(q,r,t.bR),a,new A.fS(),new A.f4(),s)},
aK(){var s,r=$.r0
if(r==null){r=v.G.window.flutterConfiguration
s=new A.jp()
if(r!=null)s.b=r
$.r0=s
r=s}return r},
kk(a){$.N()
return a},
uC(a){var s=A.a0(a)
s.toString
return s},
di(a,b){var s=a.getComputedStyle(b)
return s},
u0(a){return new A.iY(a)},
xv(){var s,r,q=$.mC
if(q!=null)return q
try{q=v.G
s=q.window.parent
if(s==null){$.mC=!1
return!1}q=s!==q.window
$.mC=q
return q}catch(r){$.mC=!0
return!0}},
u2(a){var s=a.languages
if(s==null)s=null
else{s=B.c.ab(s,new A.j0(),t.N)
s=A.aP(s,s.$ti.i("a4.E"))}return s},
ad(a,b){var s=a.createElement(b)
return s},
ah(a){return A.aJ($.x.eJ(a,t.H,t.m))},
u3(a){var s
while(a.firstChild!=null){s=a.firstChild
s.toString
a.removeChild(s)}},
w(a,b,c){a.setProperty(b,c,"")},
pR(a,b){var s=a.getContext(b)
return s},
rw(a,b){var s
$.ry=$.ry+1
s=A.ad(v.G.window.document,"canvas")
if(b!=null)s.width=b
if(a!=null)s.height=a
return s},
xR(a){return A.d6(v.G.window.fetch(a),t.X).ai(new A.nJ(),t.m)},
hN(a){return A.xq(a)},
xq(a){var s=0,r=A.t(t.d),q,p=2,o=[],n,m,l,k
var $async$hN=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:p=4
s=7
return A.i(A.xR(a),$async$hN)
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
throw A.a(new A.jx(a,m))
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$hN,r)},
u4(a){return A.d6(a.arrayBuffer(),t.X).ai(new A.j1(),t.A)},
vb(a){return A.d6(a.read(),t.X).ai(new A.lA(),t.m)},
u1(a){return A.d6(a.load(),t.X).ai(new A.iZ(),t.m)},
xe(a,b,c){var s,r,q=v.G
if(c==null)return new q.FontFace(a,A.kk(b))
else{q=q.FontFace
s=A.kk(b)
r=A.a0(c)
r.toString
return new q(a,s,r)}},
pS(a,b,c){a.addEventListener(b,c)
return new A.f9(b,a,c)},
rx(a){return new v.G.ResizeObserver(A.p3(new A.nh(a)))},
xg(a){if(v.G.window.trustedTypes!=null)return $.tu().createScriptURL(a)
return a},
hM(a){return A.xk(a)},
xk(a){var s=0,r=A.t(t.dY),q,p,o,n,m,l,k
var $async$hM=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:m={}
k=t.d
s=3
return A.i(A.hN(a.ce("FontManifest.json")),$async$hM)
case 3:l=k.a(c)
if(!l.gd1()){$.aX().$1("Font manifest does not exist at `"+l.a+"` - ignoring.")
q=new A.dp(A.c([],t.gb))
s=1
break}p=B.M.fY(B.a_)
m.a=null
o=p.ak(new A.hs(new A.nk(m),[],t.cm))
s=4
return A.i(l.gff().c5(new A.nl(o)),$async$hM)
case 4:o.D()
m=m.a
if(m==null)throw A.a(A.bP(u.g))
m=J.ov(t.j.a(m),new A.nm(),t.gd)
n=A.aP(m,m.$ti.i("a4.E"))
q=new A.dp(n)
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$hM,r)},
ud(a,b){return new A.dm()},
nv(a){var s=0,r=A.t(t.H),q,p,o
var $async$nv=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:if($.eH!==B.W){s=1
break}$.eH=B.aA
p=A.aK()
if(a!=null)p.b=a
if(!B.a.E("ext.flutter.disassemble","ext."))A.ao(A.cq("ext.flutter.disassemble","method","Must begin with ext."))
if($.r4.h(0,"ext.flutter.disassemble")!=null)A.ao(A.aw("Extension already registered: ext.flutter.disassemble",null))
$.r4.l(0,"ext.flutter.disassemble",$.x.jv(new A.nw(),t.aQ,t.N,t.ck))
p=A.aK().b
o=new A.i9(p==null?null:p.assetBase)
A.wN(o)
s=3
return A.i(A.jt(A.c([new A.nx().$0(),A.hI()],t.fG),t.H),$async$nv)
case 3:$.eH=B.X
case 1:return A.q(q,r)}})
return A.r($async$nv,r)},
pe(){var s=0,r=A.t(t.H),q,p,o,n,m
var $async$pe=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:if($.eH!==B.X){s=1
break}$.eH=B.aB
p=$.N().ga_()
if($.fP==null)$.fP=A.uO(p===B.q)
if($.oE==null)$.oE=A.un()
p=v.G
if(p.document.querySelector("meta[name=generator][content=Flutter]")==null){o=A.ad(p.document,"meta")
o.name="generator"
o.content="Flutter"
p.document.head.append(o)}p=A.aK().b
p=p==null?null:p.multiViewEnabled
if(!(p==null?!1:p)){p=A.aK().b
p=p==null?null:p.hostElement
if($.nc==null){n=$.ac()
m=new A.cw(A.oB(null,t.H),0,n,A.pT(p),A.pQ(p))
m.dw(0,n,p,null)
$.nc=m
p=n.ga0()
n=$.nc
n.toString
p.kM(n)}$.nc.toString}$.eH=B.aC
case 1:return A.q(q,r)}})
return A.r($async$pe,r)},
wN(a){if(a===$.hH)return
$.hH=a},
hI(){var s=0,r=A.t(t.H),q,p,o
var $async$hI=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:p=$.eQ().ghY()
p.K(0)
if($.qm==null)$.qm=B.au
q=$.hH
s=q!=null?2:3
break
case 2:q.toString
o=p
s=5
return A.i(A.hM(q),$async$hI)
case 5:s=4
return A.i(o.ah(b),$async$hI)
case 4:case 3:return A.q(null,r)}})
return A.r($async$hI,r)},
ub(a,b){return{addView:A.aJ(a),removeView:A.aJ(new A.jo(b))}},
uc(a,b){var s,r=A.aJ(new A.jq(b)),q=new A.jr(a)
if(typeof q=="function")A.ao(A.aw("Attempting to rewrap a JS function.",null))
s=function(c,d){return function(){return c(d)}}(A.w2,q)
s[$.eP()]=q
return{initializeEngine:r,autoStart:s}},
ua(a){return{runApp:A.aJ(new A.jn(a))}},
ox(a){return new v.G.Promise(A.p3(new A.iO(a)))},
p2(a){var s=B.d.bq(a)
return A.fb(B.d.bq((a-s)*1000),s)},
w1(a,b){var s={}
s.a=null
return new A.mE(s,a,b)},
un(){var s=new A.fx(A.j(t.N,t.L))
s.h9()
return s},
up(a){var s
A:{if(B.o===a||B.q===a){s=new A.dC(A.pi("M,2\u201ew\u2211wa2\u03a9q\u2021qb2\u02dbx\u2248xc3 c\xd4j\u2206jd2\xfee\xb4ef2\xfeu\xa8ug2\xfe\xff\u02c6ih3 h\xce\xff\u2202di3 i\xc7c\xe7cj2\xd3h\u02d9hk2\u02c7\xff\u2020tl5 l@l\xfe\xff|l\u02dcnm1~mn3 n\u0131\xff\u222bbo2\xaer\u2030rp2\xacl\xd2lq2\xc6a\xe6ar3 r\u03c0p\u220fps3 s\xd8o\xf8ot2\xa5y\xc1yu3 u\xa9g\u02ddgv2\u02dak\uf8ffkw2\xc2z\xc5zx2\u0152q\u0153qy5 y\xcff\u0192f\u02c7z\u03a9zz5 z\xa5y\u2021y\u2039\xff\u203aw.2\u221av\u25cav;4\xb5m\xcds\xd3m\xdfs/2\xb8z\u03a9z"))
break A}if(B.F===a){s=new A.dC(A.pi(';b1{bc1&cf1[fg1]gm2<m?mn1}nq3/q@q\\qv1@vw3"w?w|wx2#x)xz2(z>y'))
break A}if(B.E===a||B.A===a||B.a6===a){s=new A.dC(A.pi("8a2@q\u03a9qk1&kq3@q\xc6a\xe6aw2<z\xabzx1>xy2\xa5\xff\u2190\xffz5<z\xbby\u0141w\u0142w\u203ay;2\xb5m\xbam"))
break A}s=null}return s},
uo(a){var s
if(a.length===0)return 98784247808
s=B.br.h(0,a)
return s==null?B.a.gB(a)+98784247808:s},
u5(){var s,r=null,q=A.c([],t.dq),p=A.oz(),o=A.rA()
if($.pU)s=928
else s=896
p=new A.fg(new A.i7(q),new A.dM(new A.dj(s),!1,!1,B.P,o,p,"/",r,r,r,r,r),A.c([$.aN()],t.cd))
p.h6()
return p},
oz(){var s,r,q,p,o=v.G,n=o.window,m=A.u2(n.navigator)
if(m==null||m.length===0)return B.bf
s=A.c([],t.o)
for(n=m.length,r=0;r<m.length;m.length===n||(0,A.M)(m),++r){q=m[r]
p=new o.Intl.Locale(q)
s.push(new A.cC(p.language,p.script,p.region))}return s},
bt(a,b){if(a==null)return
b.c7(a)},
eM(a,b,c){if(a==null)return
if(b===$.x)a.$1(c)
else b.dc(a,c)},
rA(){var s,r=v.G.document.documentElement
r.toString
s=A.ph(r)
return(s==null?16:s)/16},
xa(a){var s
A:{if(0===a){s=1
break A}if(1===a){s=4
break A}if(2===a){s=2
break A}s=B.b.fS(1,a)
break A}return s},
q1(a,b,c,d){var s,r=A.ah(b)
if(c==null)d.addEventListener(a,r)
else{s=A.a0(A.a9(["passive",c],t.N,t.K))
s.toString
d.addEventListener(a,r,s)}return new A.fz(a,d,r)},
e1(a){var s=B.d.bq(a)
return A.fb(B.d.bq((a-s)*1000),s)},
rv(a,b,c){var s,r=b.gZ(),q=r.a,p=$.Z
if((p==null?$.Z=A.aY():p).b&&J.k(a.offsetX,0)&&J.k(a.offsetY,0))return A.w8(a,q)
if(c==null){p=a.target
p.toString
c=p}if(r.e.contains(c))$.pz().gfX()
if(c!==q){s=q.getBoundingClientRect()
return new A.cH(a.clientX-s.x,a.clientY-s.y)}return new A.cH(a.offsetX,a.offsetY)},
w8(a,b){var s,r,q=a.clientX,p=a.clientY
for(s=b;s.offsetParent!=null;s=r){q-=s.offsetLeft-s.scrollLeft
p-=s.offsetTop-s.scrollTop
r=s.offsetParent
r.toString}return new A.cH(q,p)},
uO(a){var s=new A.kv(A.j(t.N,t.p),a)
s.ha(a)
return s},
wF(a){},
hO(a){var s=v.G.parseFloat(a)
if(isNaN(s))return null
return s},
ph(a){var s,r
if("computedStyleMap" in a){s=a.computedStyleMap().get("font-size")
r=s==null?null:s.value}else r=null
return r==null?A.hO(A.di(v.G.window,a).getPropertyValue("font-size")):r},
pF(a){var s=a===B.N?"assertive":"polite",r=A.ad(v.G.document,"flt-announcement-"+s),q=r.style
A.w(q,"position","fixed")
A.w(q,"overflow","hidden")
A.w(q,"transform","translate(-99999px, -99999px)")
A.w(q,"width","1px")
A.w(q,"height","1px")
q=A.a0(s)
q.toString
r.setAttribute("aria-live",q)
return r},
aY(){var s,r,q=v.G,p=A.ad(q.document,"flt-announcement-host")
q.document.body.append(p)
s=A.pF(B.ai)
r=A.pF(B.N)
p.append(s)
p.append(r)
q=B.ac.t(0,$.N().ga_())?new A.iV():new A.kc()
return new A.je(new A.hU(),new A.jj(),new A.kF(q),B.D,A.c([],t.eb))},
u6(a,b){var s=t.S,r=t.fF
r=new A.jf(A.j(s,r),A.j(t.N,s),A.j(s,r),A.c([],t.q),A.c([],t.c))
r.h7(a,b)
return r},
uS(a){var s,r=$.qd
if(r!=null)s=r.a===a
else s=!1
if(s)return r
return $.qd=new A.kG(a,A.j(t.N,t.i),A.c([],t.V),$,$,$,null,null)},
uf(a){return new A.fm(a,A.j(t.N,t.i),A.c([],t.V),$,$,$,null,null)},
b4(a,b,c){A.w(a.style,b,c)},
tX(a,b){var s=new A.iI(a,A.cN(!1,t.ev))
s.h5(a,b)
return s},
pQ(a){var s,r,q
if(a!=null){s=$.rS().c
return A.tX(a,new A.P(s,A.o(s).i("P<1>")))}else{s=new A.fk(A.cN(!1,t.ev))
r=v.G
q=r.window.visualViewport
if(q==null)q=r.window
s.b=A.pS(q,"resize",A.ah(s.giG()))
return s}},
pT(a){var s,r,q,p="0",o="none"
if(a!=null){A.u3(a)
s=A.a0("custom-element")
s.toString
a.setAttribute("flt-embedding",s)
return new A.iL(a)}else{s=v.G.document.body
s.toString
r=new A.fl(s)
q=A.a0("full-page")
q.toString
s.setAttribute("flt-embedding",q)
r.hn()
A.b4(s,"position","fixed")
A.b4(s,"top",p)
A.b4(s,"right",p)
A.b4(s,"bottom",p)
A.b4(s,"left",p)
A.b4(s,"overflow","hidden")
A.b4(s,"padding",p)
A.b4(s,"margin",p)
A.b4(s,"user-select",o)
A.b4(s,"-webkit-user-select",o)
A.b4(s,"touch-action",o)
return r}},
qh(a,b,c,d){var s=A.ad(v.G.document,"style")
if(d!=null)s.nonce=d
s.id=c
b.appendChild(s)
A.x1(s,a,"normal normal 14px sans-serif")},
x1(a,b,c){var s,r,q,p=v.G
a.append(p.document.createTextNode(b+" flt-scene-host {  font: "+c+";}"+b+" flt-semantics input[type=range] {  appearance: none;  -webkit-appearance: none;  width: 100%;  position: absolute;  border: none;  top: 0;  right: 0;  bottom: 0;  left: 0;}"+b+" input::selection {  background-color: transparent;}"+b+" textarea::selection {  background-color: transparent;}"+b+" flt-semantics input,"+b+" flt-semantics textarea,"+b+' flt-semantics [contentEditable="true"] {  caret-color: transparent;}'+b+" .flt-text-editing::placeholder {  opacity: 0;}"+b+":focus { outline: rgb(0, 0, 0) none 0px;}"))
if($.N().ga4()===B.p)a.append(p.document.createTextNode(b+" * {  -webkit-tap-highlight-color: transparent;}"+b+" flt-semantics input[type=range]::-webkit-slider-thumb {  -webkit-appearance: none;}"))
if($.N().ga4()===B.t)a.append(p.document.createTextNode(b+" flt-paragraph,"+b+" flt-span {  line-height: 100%;}"))
if($.N().ga4()===B.w||$.N().ga4()===B.p)a.append(p.document.createTextNode(b+" .transparentTextEditing:-webkit-autofill,"+b+" .transparentTextEditing:-webkit-autofill:hover,"+b+" .transparentTextEditing:-webkit-autofill:focus,"+b+" .transparentTextEditing:-webkit-autofill:active {  opacity: 0 !important;}"))
r=$.N().gcN()
if(B.a.t(r,"Edg/"))try{a.append(p.document.createTextNode(b+" input::-ms-reveal {  display: none;}"))}catch(q){s=A.Q(q)
if(s!=null&&t.c0.b(s)&&A.c1(s,"DOMException"))p.window.console.warn(J.A(s))
else throw q}},
eS:function eS(a){var _=this
_.a=a
_.d=_.c=_.b=null},
i0:function i0(a,b){this.a=a
this.b=b},
i4:function i4(a){this.a=a},
i5:function i5(a){this.a=a},
i1:function i1(a){this.a=a},
i2:function i2(a){this.a=a},
i3:function i3(a){this.a=a},
i7:function i7(a){this.a=a},
mF:function mF(){},
kJ:function kJ(a,b,c,d,e){var _=this
_.a=a
_.c=b
_.d=c
_.e=d
_.f=e
_.w=_.r=null},
kK:function kK(){},
kL:function kL(){},
kM:function kM(){},
cc:function cc(a,b,c){this.a=a
this.b=b
this.c=c},
dW:function dW(a,b,c){this.a=a
this.b=b
this.c=c},
c_:function c_(a,b,c){this.a=a
this.b=b
this.c=c},
iE:function iE(){},
iu:function iu(a,b){var _=this
_.e=null
_.f=$
_.r=a
_.a=$
_.d=b},
iv:function iv(){},
iw:function iw(){},
ix:function ix(a){this.a=a},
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
iy:function iy(a,b,c){this.a=a
this.b=b
this.c=c},
c8:function c8(a){this.a=a},
ca:function ca(a){this.a=a},
f3:function f3(a){this.a=a},
f7:function f7(a,b,c){this.c=a
this.d=b
this.$ti=c},
kf:function kf(a,b){this.a=a
this.b=b},
kg:function kg(a,b){this.a=a
this.b=b},
c7:function c7(a,b,c,d){var _=this
_.a=a
_.b=b
_.d=c
_.e=$
_.f=d},
kl:function kl(a,b){this.a=a
this.c=b},
km:function km(a,b){this.a=a
this.b=b},
c9:function c9(a,b,c,d,e){var _=this
_.x=a
_.a=b
_.b=c
_.d=d
_.e=$
_.f=e},
ku:function ku(){},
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
kQ:function kQ(){},
bQ:function bQ(a,b){this.a=a
this.b=b},
jp:function jp(){this.b=null},
ff:function ff(){},
iY:function iY(a){this.a=a},
j0:function j0(){},
nJ:function nJ(){},
fn:function fn(a,b){this.a=a
this.b=b},
jz:function jz(a){this.a=a},
jy:function jy(a,b){this.a=a
this.b=b},
jx:function jx(a,b){this.a=a
this.b=b},
j1:function j1(){},
lA:function lA(){},
iZ:function iZ(){},
f9:function f9(a,b,c){this.a=a
this.b=b
this.c=c},
dh:function dh(a,b){this.a=a
this.b=b},
nh:function nh(a){this.a=a},
nb:function nb(){},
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
nk:function nk(a){this.a=a},
nl:function nl(a){this.a=a},
nm:function nm(){},
nj:function nj(){},
ap:function ap(){},
fj:function fj(){},
dm:function dm(){},
dn:function dn(){},
da:function da(){},
bX:function bX(a,b){this.a=a
this.b=b},
nw:function nw(){},
nx:function nx(){},
jo:function jo(a){this.a=a},
jq:function jq(a){this.a=a},
jr:function jr(a){this.a=a},
jn:function jn(a){this.a=a},
iO:function iO(a){this.a=a},
iM:function iM(a){this.a=a},
iN:function iN(a){this.a=a},
n_:function n_(){},
n0:function n0(){},
n1:function n1(){},
n2:function n2(){},
n3:function n3(){},
n4:function n4(){},
n5:function n5(){},
n6:function n6(){},
mE:function mE(a,b,c){this.a=a
this.b=b
this.c=c},
fx:function fx(a){this.a=$
this.b=a},
jN:function jN(a){this.a=a},
jO:function jO(a){this.a=a},
jP:function jP(a){this.a=a},
jQ:function jQ(a){this.a=a},
aZ:function aZ(a){this.a=a},
jR:function jR(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.f=d
_.r=e},
jX:function jX(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jY:function jY(a){this.a=a},
jZ:function jZ(a,b,c){this.a=a
this.b=b
this.c=c},
k_:function k_(a,b){this.a=a
this.b=b},
jT:function jT(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
jU:function jU(a,b,c){this.a=a
this.b=b
this.c=c},
jV:function jV(a,b){this.a=a
this.b=b},
jW:function jW(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jS:function jS(a,b,c){this.a=a
this.b=b
this.c=c},
k0:function k0(a,b){this.a=a
this.b=b},
f4:function f4(){},
fg:function fg(a,b,c){var _=this
_.a=$
_.b=a
_.c=b
_.f=c
_.z=_.w=_.r=$
_.ok=_.k4=_.k1=null},
jd:function jd(a){this.a=a},
j9:function j9(a){this.a=a},
jb:function jb(a,b){this.a=a
this.b=b},
jc:function jc(){},
ja:function ja(a){this.a=a},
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
kh:function kh(a){this.a=a},
i6:function i6(){},
h8:function h8(a,b,c,d){var _=this
_.c=a
_.d=b
_.r=_.f=_.e=$
_.a=c
_.b=d},
ls:function ls(a){this.a=a},
lr:function lr(a){this.a=a},
lt:function lt(a){this.a=a},
fA:function fA(a){this.a=a},
k8:function k8(a){this.a=a},
k9:function k9(a,b){this.a=a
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
lc:function lc(a){this.a=a},
ld:function ld(a){this.a=a},
le:function le(a){this.a=a},
lf:function lf(a){this.a=a},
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
kA:function kA(){this.a=null},
kB:function kB(){},
kp:function kp(a,b,c){var _=this
_.a=null
_.b=a
_.d=b
_.e=c
_.f=$},
f0:function f0(){this.a=null
this.c=!1},
kr:function kr(){},
fz:function fz(a,b,c){this.a=a
this.b=b
this.c=c},
lp:function lp(){},
lq:function lq(a){this.a=a},
mt:function mt(){},
mu:function mu(a){this.a=a},
b2:function b2(a,b){this.a=a
this.b=b},
cS:function cS(){this.a=0},
lZ:function lZ(a,b,c){var _=this
_.r=a
_.a=b
_.b=c
_.c=null
_.f=_.e=_.d=!1},
m0:function m0(){},
m_:function m_(a,b,c){this.a=a
this.b=b
this.c=c},
m2:function m2(a){this.a=a},
m1:function m1(a){this.a=a},
m3:function m3(a){this.a=a},
m4:function m4(a){this.a=a},
m5:function m5(a){this.a=a},
m6:function m6(a){this.a=a},
m7:function m7(a){this.a=a},
cV:function cV(a,b){this.a=null
this.b=a
this.c=b},
lN:function lN(a){this.a=a
this.b=0},
lO:function lO(a,b){this.a=a
this.b=b},
kq:function kq(){},
oN:function oN(){},
kv:function kv(a,b){this.a=a
this.b=0
this.c=b},
kw:function kw(a){this.a=a},
kx:function kx(a,b,c){this.a=a
this.b=b
this.c=c},
ky:function ky(a){this.a=a},
dP:function dP(){},
eU:function eU(a,b){this.a=a
this.b=b},
hU:function hU(){},
dj:function dj(a){this.a=a},
ds:function ds(a,b){this.a=a
this.b=b},
je:function je(a,b,c,d,e){var _=this
_.a=a
_.b=!1
_.c=b
_.d=c
_.f=d
_.r=null
_.w=e},
jj:function jj(){},
ji:function ji(a){this.a=a},
jf:function jf(a,b,c,d,e){var _=this
_.c=null
_.e=a
_.f=b
_.r=c
_.w=d
_.x=e},
jh:function jh(a){this.a=a},
jg:function jg(a,b){this.a=a
this.b=b},
kF:function kF(a){this.a=a},
kE:function kE(){},
iV:function iV(){this.b=null
this.a=$},
iW:function iW(a){this.a=a},
kc:function kc(){var _=this
_.c=_.b=null
_.d=0
_.e=!1
_.a=$},
ke:function ke(a){this.a=a},
kd:function kd(a){this.a=a},
kG:function kG(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
kb:function kb(a,b){this.a=a
this.b=b},
ko:function ko(a,b,c){this.a=a
this.b=b
this.c=c},
jE:function jE(){},
jF:function jF(){},
iH:function iH(){},
fm:function fm(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
kz:function kz(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
iS:function iS(){},
jA:function jA(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
hV:function hV(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
jk:function jk(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
kX:function kX(){},
kY:function kY(){},
fo:function fo(){this.f=this.a=$},
eV:function eV(a,b){this.a=a
this.b=b},
iI:function iI(a,b){var _=this
_.b=a
_.d=_.c=$
_.e=b},
iJ:function iJ(a){this.a=a},
iK:function iK(a){this.a=a},
f6:function f6(){},
fk:function fk(a){this.b=$
this.c=a},
f8:function f8(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=$},
j_:function j_(a,b,c,d){var _=this
_.a=a
_.d=b
_.e=c
_.f=d
_.r=null},
iL:function iL(a){this.a=a
this.b=$},
fl:function fl(a){this.a=a},
fi:function fi(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
jw:function jw(a,b){this.a=a
this.b=b},
mX:function mX(){},
lg:function lg(){},
lh:function lh(a,b,c){this.a=a
this.b=b
this.c=c},
bv:function bv(){},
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
hD:function hD(){},
oC:function oC(){},
pb(){return $},
iz(a,b,c){if(t.Q.b(a))return new A.ea(a,b.i("@<0>").G(c).i("ea<1,2>"))
return new A.bR(a,b.i("@<0>").G(c).i("bR<1,2>"))},
q0(a){return new A.bw("Field '"+a+"' has been assigned during initialization.")},
oF(a){return new A.bw("Field '"+a+"' has not been initialized.")},
uq(a){return new A.bw("Field '"+a+"' has already been initialized.")},
nr(a){var s,r=a^48
if(r<=9)return r
s=a|32
if(97<=s&&s<=102)return s-87
return-1},
bk(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
kR(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
eL(a,b,c){return a},
pf(a){var s,r
for(s=$.cn.length,r=0;r<s;++r)if(a===$.cn[r])return!0
return!1},
dU(a,b,c,d){A.aF(b,"start")
if(c!=null){A.aF(c,"end")
if(b>c)A.ao(A.a5(b,0,c,"start",null))}return new A.dT(a,b,c,d.i("dT<0>"))},
k7(a,b,c,d){if(t.Q.b(a))return new A.bY(a,b,c.i("@<0>").G(d).i("bY<1,2>"))
return new A.ba(a,b,c.i("@<0>").G(d).i("ba<1,2>"))},
qe(a,b,c){var s="count"
if(t.Q.b(a)){A.i8(b,s)
A.aF(b,s)
return new A.cv(a,b,c.i("cv<0>"))}A.i8(b,s)
A.aF(b,s)
return new A.bi(a,b,c.i("bi<0>"))},
b0(){return new A.bj("No element")},
pW(){return new A.bj("Too few elements")},
bF:function bF(){},
eY:function eY(a,b){this.a=a
this.$ti=b},
bR:function bR(a,b){this.a=a
this.$ti=b},
ea:function ea(a,b){this.a=a
this.$ti=b},
e3:function e3(){},
lw:function lw(a,b){this.a=a
this.b=b},
bS:function bS(a,b){this.a=a
this.$ti=b},
bT:function bT(a,b){this.a=a
this.$ti=b},
iB:function iB(a,b){this.a=a
this.b=b},
iA:function iA(a){this.a=a},
bw:function bw(a){this.a=a},
bV:function bV(a){this.a=a},
nF:function nF(){},
kH:function kH(){},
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
ba:function ba(a,b,c){this.a=a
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
bi:function bi(a,b,c){this.a=a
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
tW(){throw A.a(A.V("Cannot modify constant Set"))},
rM(a){var s=v.mangledGlobalNames[a]
if(s!=null)return s
return"minified:"+a},
rE(a,b){var s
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
uI(a){var s,r
if(!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(a))return null
s=parseFloat(a)
if(isNaN(s)){r=B.a.a3(a)
if(r==="NaN"||r==="+NaN"||r==="-NaN")return s
return null}return s},
fN(a){var s,r,q,p
if(a instanceof A.n)return A.aB(A.aW(a),null)
s=J.bM(a)
if(s===B.aH||s===B.aJ||t.ak.b(a)){r=B.S(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.aB(A.aW(a),null)},
q9(a){var s,r,q
if(a==null||typeof a=="number"||A.hJ(a))return J.A(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.bU)return a.j(0)
if(a instanceof A.cW)return a.eu(!0)
s=$.tt()
for(r=0;r<1;++r){q=s[r].kT(a)
if(q!=null)return q}return"Instance of '"+A.fN(a)+"'"},
uF(){if(!!self.location)return self.location.href
return null},
q5(a){var s,r,q,p,o=a.length
if(o<=500)return String.fromCharCode.apply(null,a)
for(s="",r=0;r<o;r=q){q=r+500
p=q<o?q:o
s+=String.fromCharCode.apply(null,a.slice(r,p))}return s},
uJ(a){var s,r,q,p=A.c([],t.t)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.M)(a),++r){q=a[r]
if(!A.mZ(q))throw A.a(A.eK(q))
if(q<=65535)p.push(q)
else if(q<=1114111){p.push(55296+(B.b.bL(q-65536,10)&1023))
p.push(56320+(q&1023))}else throw A.a(A.eK(q))}return A.q5(p)},
qa(a){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(!A.mZ(q))throw A.a(A.eK(q))
if(q<0)throw A.a(A.eK(q))
if(q>65535)return A.uJ(a)}return A.q5(a)},
uK(a,b,c){var s,r,q,p
if(c<=500&&b===0&&c===a.length)return String.fromCharCode.apply(null,a)
for(s=b,r="";s<c;s=q){q=s+500
p=q<c?q:c
r+=String.fromCharCode.apply(null,a.subarray(s,p))}return r},
al(a){var s
if(0<=a){if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.b.bL(s,10)|55296)>>>0,s&1023|56320)}}throw A.a(A.a5(a,0,1114111,null,null))},
uL(a,b,c,d,e,f,g,h,i){var s,r,q,p=b-1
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
kt(a){return a.c?A.ak(a).getUTCMonth()+1:A.ak(a).getMonth()+1},
ks(a){return a.c?A.ak(a).getUTCDate()+0:A.ak(a).getDate()+0},
oL(a){return a.c?A.ak(a).getUTCHours()+0:A.ak(a).getHours()+0},
oM(a){return a.c?A.ak(a).getUTCMinutes()+0:A.ak(a).getMinutes()+0},
q8(a){return a.c?A.ak(a).getUTCSeconds()+0:A.ak(a).getSeconds()+0},
q7(a){return a.c?A.ak(a).getUTCMilliseconds()+0:A.ak(a).getMilliseconds()+0},
uH(a){return B.b.a7((a.c?A.ak(a).getUTCDay()+0:A.ak(a).getDay()+0)+6,7)+1},
uG(a){var s=a.$thrownJsError
if(s==null)return null
return A.aL(s)},
qb(a,b){var s
if(a.$thrownJsError==null){s=new Error()
A.X(a,s)
a.$thrownJsError=s
s.stack=b.j(0)}},
pc(a,b){var s,r="index"
if(!A.mZ(b))return new A.aO(!0,b,r,null)
s=J.aa(a)
if(b<0||b>=s)return A.fq(b,s,a,null,r)
return A.uN(b,r)},
xh(a,b,c){if(a>c)return A.a5(a,0,c,"start",null)
if(b!=null)if(b<a||b>c)return A.a5(b,a,c,"end",null)
return new A.aO(!0,b,"end",null)},
eK(a){return new A.aO(!0,a,null,null)},
a(a){return A.X(a,new Error())},
X(a,b){var s
if(a==null)a=new A.bl()
b.dartException=a
s=A.y5
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
y5(){return J.A(this.dartException)},
ao(a,b){throw A.X(a,b==null?new Error():b)},
a1(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.ao(A.wc(a,b,c),s)},
wc(a,b,c){var s,r,q,p,o,n,m,l,k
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
bm(a){var s,r,q,p,o,n
a=A.rJ(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.c([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.l_(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
l0(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
qq(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
oD(a,b){var s=b==null,r=s?null:b.method
return new A.fv(a,r,s?null:b.receiver)},
Q(a){if(a==null)return new A.kj(a)
if(a instanceof A.dk)return A.bO(a,a.a)
if(typeof a!=="object")return a
if("dartException" in a)return A.bO(a,a.dartException)
return A.wX(a)},
bO(a,b){if(t.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
wX(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.b.bL(r,16)&8191)===10)switch(q){case 438:return A.bO(a,A.oD(A.d(s)+" (Error "+q+")",null))
case 445:case 5007:A.d(s)
return A.bO(a,new A.dL())}}if(a instanceof TypeError){p=$.rX()
o=$.rY()
n=$.rZ()
m=$.t_()
l=$.t2()
k=$.t3()
j=$.t1()
$.t0()
i=$.t5()
h=$.t4()
g=p.ac(s)
if(g!=null)return A.bO(a,A.oD(s,g))
else{g=o.ac(s)
if(g!=null){g.method="call"
return A.bO(a,A.oD(s,g))}else if(n.ac(s)!=null||m.ac(s)!=null||l.ac(s)!=null||k.ac(s)!=null||j.ac(s)!=null||m.ac(s)!=null||i.ac(s)!=null||h.ac(s)!=null)return A.bO(a,new A.dL())}return A.bO(a,new A.fX(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.dR()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.bO(a,new A.aO(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.dR()
return a},
aL(a){var s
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
x9(a){if(typeof a=="number")return B.d.gB(a)
if(a instanceof A.ev)return A.cJ(a)
if(a instanceof A.cW)return a.gB(a)
return A.eN(a)},
rz(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.l(0,a[s],a[r])}return b},
xl(a,b){var s,r=a.length
for(s=0;s<r;++s)b.v(0,a[s])
return b},
wq(a,b,c,d,e,f){switch(b){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.a(A.a8("Unsupported number of arguments for wrapped closure"))},
d4(a,b){var s=a.$identity
if(!!s)return s
s=A.xb(a,b)
a.$identity=s
return s},
xb(a,b){var s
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
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.wq)},
tT(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.kN().constructor.prototype):Object.create(new A.db(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.pM(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.tP(a1,h,g)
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
tP(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.a("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.tK)}throw A.a("Error in functionType of tearoff")},
tQ(a,b,c,d){var s=A.pK
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
pM(a,b,c,d){if(c)return A.tS(a,b,d)
return A.tQ(b.length,d,a,b)},
tR(a,b,c,d){var s=A.pK,r=A.tL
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
tS(a,b,c){var s,r
if($.pI==null)$.pI=A.pH("interceptor")
if($.pJ==null)$.pJ=A.pH("receiver")
s=b.length
r=A.tR(s,c,a,b)
return r},
p9(a){return A.tT(a)},
tK(a,b){return A.eA(v.typeUniverse,A.aW(a.a),b)},
pK(a){return a.a},
tL(a){return a.b},
pH(a){var s,r,q,p=new A.db("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.a(A.aw("Field name "+a+" not found.",null))},
rC(a){return v.getIsolateTag(a)},
oq(){return v.G},
zn(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
xx(a){var s,r,q,p,o,n=$.rD.$1(a),m=$.ni[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.ny[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=$.rs.$2(a,n)
if(q!=null){m=$.ni[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.ny[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.nE(s)
$.ni[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.ny[n]=s
return s}if(p==="-"){o=A.nE(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.rH(a,s)
if(p==="*")throw A.a(A.qr(n))
if(v.leafTags[n]===true){o=A.nE(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.rH(a,s)},
rH(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.pg(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
nE(a){return J.pg(a,!1,null,!!a.$iax)},
xz(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.nE(s)
else return J.pg(s,c,null,null)},
xs(){if(!0===$.pd)return
$.pd=!0
A.xt()},
xt(){var s,r,q,p,o,n,m,l
$.ni=Object.create(null)
$.ny=Object.create(null)
A.xr()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.rI.$1(o)
if(n!=null){m=A.xz(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
xr(){var s,r,q,p,o,n,m=B.an()
m=A.d3(B.ao,A.d3(B.ap,A.d3(B.T,A.d3(B.T,A.d3(B.aq,A.d3(B.ar,A.d3(B.as(B.S),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.rD=new A.ns(p)
$.rs=new A.nt(o)
$.rI=new A.nu(n)},
d3(a,b){return a(b)||b},
vl(a,b){var s
for(s=0;s<a.length;++s)if(!J.k(a[s],b[s]))return!1
return!0},
xf(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
pZ(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.a(A.W("Illegal RegExp pattern ("+String(o)+")",a,null))},
y1(a,b,c){var s=a.indexOf(b,c)
return s>=0},
xi(a){if(a.indexOf("$",0)>=0)return a.replace(/\$/g,"$$$$")
return a},
rJ(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
eO(a,b,c){var s=A.y2(a,b,c)
return s},
y2(a,b,c){var s,r,q
if(b===""){if(a==="")return c
s=a.length
for(r=c,q=0;q<s;++q)r=r+a[q]+c
return r.charCodeAt(0)==0?r:r}if(a.indexOf(b,0)<0)return a
if(a.length<500||c.indexOf("$",0)>=0)return a.split(b).join(c)
return a.replace(new RegExp(A.rJ(b),"g"),A.xi(c))},
y3(a,b,c,d){var s=a.indexOf(b,d)
if(s<0)return a
return A.rL(a,s,s+b.length,c)},
rL(a,b,c,d){return a.substring(0,b)+d+a.substring(c)},
bq:function bq(a,b){this.a=a
this.b=b},
hq:function hq(a,b){this.a=a
this.b=b},
br:function br(a,b){this.a=a
this.b=b},
em:function em(a,b,c){this.a=a
this.b=b
this.c=c},
en:function en(a){this.a=a},
cu:function cu(){},
af:function af(a,b,c){this.a=a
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
l_:function l_(a,b,c,d,e,f){var _=this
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
kj:function kj(a){this.a=a},
dk:function dk(a,b){this.a=a
this.b=b},
ep:function ep(a){this.a=a
this.b=null},
bU:function bU(){},
iF:function iF(){},
iG:function iG(){},
kS:function kS(){},
kN:function kN(){},
db:function db(a,b){this.a=a
this.b=b},
fT:function fT(a){this.a=a},
aE:function aE(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
jH:function jH(a,b){this.a=a
this.b=b},
k1:function k1(a,b){var _=this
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
b9:function b9(a,b){this.a=a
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
ns:function ns(a){this.a=a},
nt:function nt(a){this.a=a},
nu:function nu(a){this.a=a},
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
li:function li(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
dS:function dS(a,b){this.a=a
this.c=b},
hw:function hw(a,b,c){this.a=a
this.b=b
this.c=c},
me:function me(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
y4(a){throw A.X(A.q0(a),new Error())},
I(){throw A.X(A.oF(""),new Error())},
or(){throw A.X(A.uq(""),new Error())},
Y(){throw A.X(A.q0(""),new Error())},
e4(a){var s=new A.lx(a)
return s.b=s},
lx:function lx(a){this.a=a
this.b=null},
mG(a,b,c){},
r2(a){return a},
ux(a,b,c){var s
A.mG(a,b,c)
s=new DataView(a,b)
return s},
uy(a){return new Int8Array(a)},
uz(a){return new Uint16Array(a)},
uA(a){return new Uint8Array(a)},
uB(a,b,c){A.mG(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
bs(a,b,c){if(a>>>0!==a||a>=c)throw A.a(A.pc(b,a))},
w7(a,b,c){var s
if(!(a>>>0!==a))s=b>>>0!==b||a>b||b>c
else s=!0
if(s)throw A.a(A.xh(a,b,c))
return b},
cF:function cF(){},
cE:function cE(){},
dI:function dI(){},
hA:function hA(a){this.a=a},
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
bc:function bc(){},
ei:function ei(){},
ej:function ej(){},
ek:function ek(){},
el:function el(){},
oO(a,b){var s=b.c
return s==null?b.c=A.ey(a,"G",[b.x]):s},
qc(a){var s=a.w
if(s===6||s===7)return A.qc(a.x)
return s===11||s===12},
uR(a){return a.as},
xP(a,b){var s,r=b.length
for(s=0;s<r;++s)if(!a[s].b(b[s]))return!1
return!0},
a7(a){return A.mm(v.typeUniverse,a,!1)},
cm(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.cm(a1,s,a3,a4)
if(r===s)return a2
return A.qK(a1,r,!0)
case 7:s=a2.x
r=A.cm(a1,s,a3,a4)
if(r===s)return a2
return A.qJ(a1,r,!0)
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
return A.qL(a1,k,i)
case 11:h=a2.x
g=A.cm(a1,h,a3,a4)
f=a2.y
e=A.wS(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.qI(a1,g,e)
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
d2(a,b,c,d){var s,r,q,p,o=b.length,n=A.ms(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.cm(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
wT(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.ms(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.cm(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
wS(a,b,c,d){var s,r=b.a,q=A.d2(a,r,c,d),p=b.b,o=A.d2(a,p,c,d),n=b.c,m=A.wT(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.he()
s.a=q
s.b=o
s.c=m
return s},
c(a,b){a[v.arrayRti]=b
return a},
pa(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.xo(s)
return a.$S()}return null},
xu(a,b){var s
if(A.qc(b))if(a instanceof A.bU){s=A.pa(a)
if(s!=null)return s}return A.aW(a)},
aW(a){if(a instanceof A.n)return A.o(a)
if(Array.isArray(a))return A.aV(a)
return A.p4(J.bM(a))},
aV(a){var s=a[v.arrayRti],r=t.F
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
o(a){var s=a.$ti
return s!=null?s:A.p4(a)},
p4(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.wo(a,s)},
wo(a,b){var s=a instanceof A.bU?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.vw(v.typeUniverse,s.name)
b.$ccache=r
return r},
xo(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.mm(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
nq(a){return A.as(A.o(a))},
p7(a){var s
if(a instanceof A.cW)return a.e_()
s=a instanceof A.bU?A.pa(a):null
if(s!=null)return s
if(t.dm.b(a))return J.pD(a).a
if(Array.isArray(a))return A.aV(a)
return A.aW(a)},
as(a){var s=a.r
return s==null?a.r=new A.ev(a):s},
xj(a,b){var s,r,q=b,p=q.length
if(p===0)return t.bQ
s=A.eA(v.typeUniverse,A.p7(q[0]),"@<0>")
for(r=1;r<p;++r)s=A.qM(v.typeUniverse,s,A.p7(q[r]))
return A.eA(v.typeUniverse,s,a)},
aM(a){return A.as(A.mm(v.typeUniverse,a,!1))},
wn(a){var s=this
s.b=A.wQ(s)
return s.b(a)},
wQ(a){var s,r,q,p
if(a===t.K)return A.wy
if(A.cp(a))return A.wC
s=a.w
if(s===6)return A.wi
if(s===1)return A.r9
if(s===7)return A.ws
r=A.wO(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.cp)){a.f="$i"+q
if(q==="v")return A.ww
if(a===t.m)return A.wv
return A.wB}}else if(s===10){p=A.xf(a.x,a.y)
return p==null?A.r9:p}return A.wg},
wO(a){if(a.w===8){if(a===t.S)return A.mZ
if(a===t.i||a===t.n)return A.wx
if(a===t.N)return A.wA
if(a===t.y)return A.hJ}return null},
wm(a){var s=this,r=A.wf
if(A.cp(s))r=A.vV
else if(s===t.K)r=A.vU
else if(A.d5(s)){r=A.wh
if(s===t.h6)r=A.vS
else if(s===t.dk)r=A.aI
else if(s===t.fQ)r=A.vP
else if(s===t.cg)r=A.vT
else if(s===t.cD)r=A.hF
else if(s===t.bX)r=A.qZ}else if(s===t.S)r=A.vR
else if(s===t.N)r=A.aH
else if(s===t.y)r=A.mx
else if(s===t.n)r=A.hG
else if(s===t.i)r=A.vQ
else if(s===t.m)r=A.ab
s.a=r
return s.a(a)},
wg(a){var s=this
if(a==null)return A.d5(s)
return A.xw(v.typeUniverse,A.xu(a,s),s)},
wi(a){if(a==null)return!0
return this.x.b(a)},
wB(a){var s,r=this
if(a==null)return A.d5(r)
s=r.f
if(a instanceof A.n)return!!a[s]
return!!J.bM(a)[s]},
ww(a){var s,r=this
if(a==null)return A.d5(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.n)return!!a[s]
return!!J.bM(a)[s]},
wv(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.n)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
r8(a){if(typeof a=="object"){if(a instanceof A.n)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
wf(a){var s=this
if(a==null){if(A.d5(s))return a}else if(s.b(a))return a
throw A.X(A.r3(a,s),new Error())},
wh(a){var s=this
if(a==null||s.b(a))return a
throw A.X(A.r3(a,s),new Error())},
r3(a,b){return new A.ew("TypeError: "+A.qy(a,A.aB(b,null)))},
qy(a,b){return A.fh(a)+": type '"+A.aB(A.p7(a),null)+"' is not a subtype of type '"+b+"'"},
aG(a,b){return new A.ew("TypeError: "+A.qy(a,b))},
ws(a){var s=this
return s.x.b(a)||A.oO(v.typeUniverse,s).b(a)},
wy(a){return a!=null},
vU(a){if(a!=null)return a
throw A.X(A.aG(a,"Object"),new Error())},
wC(a){return!0},
vV(a){return a},
r9(a){return!1},
hJ(a){return!0===a||!1===a},
mx(a){if(!0===a)return!0
if(!1===a)return!1
throw A.X(A.aG(a,"bool"),new Error())},
vP(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.X(A.aG(a,"bool?"),new Error())},
vQ(a){if(typeof a=="number")return a
throw A.X(A.aG(a,"double"),new Error())},
hF(a){if(typeof a=="number")return a
if(a==null)return a
throw A.X(A.aG(a,"double?"),new Error())},
mZ(a){return typeof a=="number"&&Math.floor(a)===a},
vR(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.X(A.aG(a,"int"),new Error())},
vS(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.X(A.aG(a,"int?"),new Error())},
wx(a){return typeof a=="number"},
hG(a){if(typeof a=="number")return a
throw A.X(A.aG(a,"num"),new Error())},
vT(a){if(typeof a=="number")return a
if(a==null)return a
throw A.X(A.aG(a,"num?"),new Error())},
wA(a){return typeof a=="string"},
aH(a){if(typeof a=="string")return a
throw A.X(A.aG(a,"String"),new Error())},
aI(a){if(typeof a=="string")return a
if(a==null)return a
throw A.X(A.aG(a,"String?"),new Error())},
ab(a){if(A.r8(a))return a
throw A.X(A.aG(a,"JSObject"),new Error())},
qZ(a){if(a==null)return a
if(A.r8(a))return a
throw A.X(A.aG(a,"JSObject?"),new Error())},
rn(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.aB(a[q],b)
return s},
wI(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.rn(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.aB(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
r5(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=", ",a0=null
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
if(m===8){p=A.wW(a.x)
o=a.y
return o.length>0?p+("<"+A.rn(o,b)+">"):p}if(m===10)return A.wI(a,b)
if(m===11)return A.r5(a,b,null)
if(m===12)return A.r5(a.x,b,a.y)
if(m===13){n=a.x
return b[b.length-1-n]}return"?"},
wW(a){var s=v.mangledGlobalNames[a]
if(s!=null)return s
return"minified:"+a},
vx(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
vw(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.mm(a,b,!1)
else if(typeof m=="number"){s=m
r=A.ez(a,5,"#")
q=A.ms(s)
for(p=0;p<s;++p)q[p]=r
o=A.ey(a,b,q)
n[b]=o
return o}else return m},
vv(a,b){return A.qW(a.tR,b)},
vu(a,b){return A.qW(a.eT,b)},
mm(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.qE(A.qC(a,null,b,!1))
r.set(b,s)
return s},
eA(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.qE(A.qC(a,b,c,!0))
q.set(c,r)
return r},
qM(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.oY(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
bJ(a,b){b.a=A.wm
b.b=A.wn
return b},
ez(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.aQ(null,null)
s.w=b
s.as=c
r=A.bJ(a,s)
a.eC.set(c,r)
return r},
qK(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.vs(a,b,r,c)
a.eC.set(r,s)
return s},
vs(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.cp(b))if(!(b===t.b||b===t.T))if(s!==6)r=s===7&&A.d5(b.x)
if(r)return b
else if(s===1)return t.b}q=new A.aQ(null,null)
q.w=6
q.x=b
q.as=c
return A.bJ(a,q)},
qJ(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.vq(a,b,r,c)
a.eC.set(r,s)
return s},
vq(a,b,c,d){var s,r
if(d){s=b.w
if(A.cp(b)||b===t.K)return b
else if(s===1)return A.ey(a,"G",[b])
else if(b===t.b||b===t.T)return t.bH}r=new A.aQ(null,null)
r.w=7
r.x=b
r.as=c
return A.bJ(a,r)},
vt(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.aQ(null,null)
s.w=13
s.x=b
s.as=q
r=A.bJ(a,s)
a.eC.set(q,r)
return r},
ex(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
vp(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
ey(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.ex(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.aQ(null,null)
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
o=new A.aQ(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.bJ(a,o)
a.eC.set(q,n)
return n},
qL(a,b,c){var s,r,q="+"+(b+"("+A.ex(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.aQ(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.bJ(a,s)
a.eC.set(q,r)
return r},
qI(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.ex(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.ex(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.vp(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.aQ(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.bJ(a,p)
a.eC.set(r,o)
return o},
oZ(a,b,c,d){var s,r=b.as+("<"+A.ex(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.vr(a,b,c,r,d)
a.eC.set(r,s)
return s},
vr(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.ms(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.cm(a,b,r,0)
m=A.d2(a,c,r,0)
return A.oZ(a,n,m,c!==m)}}l=new A.aQ(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.bJ(a,l)},
qC(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
qE(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.vg(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.qD(a,r,l,k,!1)
else if(q===46)r=A.qD(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.cl(a.u,a.e,k.pop()))
break
case 94:k.push(A.vt(a.u,k.pop()))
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
case 62:A.vi(a,k)
break
case 38:A.vh(a,k)
break
case 63:p=a.u
k.push(A.qK(p,A.cl(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.qJ(p,A.cl(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.vf(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.qF(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.vk(a.u,a.e,o)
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
vg(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
qD(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.vx(s,o.x)[p]
if(n==null)A.ao('No "'+p+'" in "'+A.uR(o)+'"')
d.push(A.eA(s,o,n))}else d.push(p)
return m},
vi(a,b){var s,r=a.u,q=A.qB(a,b),p=b.pop()
if(typeof p=="string")b.push(A.ey(r,p,q))
else{s=A.cl(r,a.e,p)
switch(s.w){case 11:b.push(A.oZ(r,s,q,a.n))
break
default:b.push(A.oY(r,s,q))
break}}},
vf(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.qB(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.cl(p,a.e,o)
q=new A.he()
q.a=s
q.b=n
q.c=m
b.push(A.qI(p,r,q))
return
case-4:b.push(A.qL(p,b.pop(),s))
return
default:throw A.a(A.bP("Unexpected state under `()`: "+A.d(o)))}},
vh(a,b){var s=b.pop()
if(0===s){b.push(A.ez(a.u,1,"0&"))
return}if(1===s){b.push(A.ez(a.u,4,"1&"))
return}throw A.a(A.bP("Unexpected extended operation "+A.d(s)))},
qB(a,b){var s=b.splice(a.p)
A.qF(a.u,a.e,s)
a.p=b.pop()
return s},
cl(a,b,c){if(typeof c=="string")return A.ey(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.vj(a,b,c)}else return c},
qF(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.cl(a,b,c[s])},
vk(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.cl(a,b,c[s])},
vj(a,b,c){var s,r,q=b.w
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
xw(a,b,c){var s,r=b.d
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
if(!A.a6(a,j,c,i,e)||!A.a6(a,i,e,j,c))return!1}return A.r7(a,b.x,c,d.x,e)}if(q===11){if(b===t.L)return!0
if(p)return!1
return A.r7(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.wu(a,b,c,d,e)}if(o&&q===10)return A.wz(a,b,c,d,e)
return!1},
r7(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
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
wu(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.eA(a,b,r[o])
return A.qY(a,p,null,c,d.y,e)}return A.qY(a,b.y,null,c,d.y,e)},
qY(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.a6(a,b[s],d,e[s],f))return!1
return!0},
wz(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.a6(a,r[s],c,q[s],e))return!1
return!0},
d5(a){var s=a.w,r=!0
if(!(a===t.b||a===t.T))if(!A.cp(a))if(s!==6)r=s===7&&A.d5(a.x)
return r},
cp(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.X},
qW(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
ms(a){return a>0?new Array(a):v.typeUniverse.sEA},
aQ:function aQ(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
he:function he(){this.c=this.b=this.a=null},
ev:function ev(a){this.a=a},
hd:function hd(){},
ew:function ew(a){this.a=a},
xp(a,b){var s,r
if(B.a.E(a,"Digit"))return a.charCodeAt(5)
s=b.charCodeAt(0)
if(b.length<=1)r=!(s>=32&&s<=127)
else r=!0
if(r){r=B.a3.h(0,a)
return r==null?null:r.charCodeAt(0)}if(!(s>=$.ti()&&s<=$.tj()))r=s>=$.tp()&&s<=$.tq()
else r=!0
if(r)return b.toLowerCase().charCodeAt(0)
return null},
vm(a){var s=B.a3.gaf(),r=A.j(t.S,t.N)
r.jn(A.k7(s,new A.mh(),s.$ti.i("f.E"),t.a9))
return new A.mg(a,r)},
wV(a){var s,r,q,p,o=a.fk(),n=A.j(t.N,t.S)
for(s=a.a,r=0;r<o;++r){q=a.kH()
p=a.c
a.c=p+1
n.l(0,q,s.charCodeAt(p))}return n},
pi(a){var s,r,q,p,o=A.vm(a),n=o.fk(),m=A.j(t.N,t.g6)
for(s=o.a,r=o.b,q=0;q<n;++q){p=o.c
o.c=p+1
p=r.h(0,s.charCodeAt(p))
p.toString
m.l(0,p,A.wV(o))}return m},
w6(a){if(a==null||a.length>=2)return null
return a.toLowerCase().charCodeAt(0)},
mg:function mg(a,b){this.a=a
this.b=b
this.c=0},
mh:function mh(){},
dC:function dC(a){this.a=a},
v4(){var s,r,q
if(self.scheduleImmediate!=null)return A.x2()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.d4(new A.lk(s),1)).observe(r,{childList:true})
return new A.lj(s,r,q)}else if(self.setImmediate!=null)return A.x3()
return A.x4()},
v5(a){self.scheduleImmediate(A.d4(new A.ll(a),0))},
v6(a){self.setImmediate(A.d4(new A.lm(a),0))},
v7(a){A.oR(B.y,a)},
oR(a,b){var s=B.b.V(a.a,1000)
return A.vn(s<0?0:s,b)},
qn(a,b){var s=B.b.V(a.a,1000)
return A.vo(s<0?0:s,b)},
vn(a,b){var s=new A.eu(!0)
s.hb(a,b)
return s},
vo(a,b){var s=new A.eu(!1)
s.hc(a,b)
return s},
t(a){return new A.e_(new A.C($.x,a.i("C<0>")),a.i("e_<0>"))},
r(a,b){a.$2(0,null)
b.b=!0
return b.a},
i(a,b){A.vW(a,b)},
q(a,b){b.aE(a)},
p(a,b){b.cT(A.Q(a),A.aL(a))},
vW(a,b){var s,r,q=new A.my(b),p=new A.mz(b)
if(a instanceof A.C)a.es(q,p,t.z)
else{s=t.z
if(a instanceof A.C)a.bp(q,p,s)
else{r=new A.C($.x,t.eI)
r.a=8
r.c=a
r.es(q,p,s)}}},
u(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(r){e=r
d=c}}}}(a,1)
return $.x.da(new A.nd(s))},
qH(a,b,c){return 0},
ia(a){var s
if(t.C.b(a)){s=a.gb4()
if(s!=null)return s}return B.x},
oB(a,b){var s=a==null?b.a(a):a,r=new A.C($.x,b.i("C<0>"))
r.aB(s)
return r},
ue(a,b){var s
if(!b.b(null))throw A.a(A.cq(null,"computation","The type parameter is not nullable"))
s=new A.C($.x,b.i("C<0>"))
A.aT(a,new A.js(null,s,b))
return s},
jt(a,b){var s,r,q,p,o,n,m,l,k,j,i,h={},g=null,f=!1,e=new A.C($.x,b.i("C<v<0>>"))
h.a=null
h.b=0
h.c=h.d=null
s=new A.jv(h,g,f,e)
try{for(n=a.length,m=t.b,l=0,k=0;l<a.length;a.length===n||(0,A.M)(a),++l){r=a[l]
q=k
r.bp(new A.ju(h,q,e,b,g,f),s,m)
k=++h.b}if(k===0){n=e
n.bA(A.c([],b.i("m<0>")))
return n}h.a=A.c6(k,null,!1,b.i("0?"))}catch(j){p=A.Q(j)
o=A.aL(j)
if(h.b===0||f){n=e
m=p
k=o
i=A.r6(m,k)
m=new A.ae(m,k==null?A.ia(m):k)
n.bx(m)
return n}else{h.d=p
h.c=o}}return e},
r6(a,b){if($.x===B.h)return null
return null},
wp(a,b){if($.x!==B.h)A.r6(a,b)
if(b==null)if(t.C.b(a)){b=a.gb4()
if(b==null){A.qb(a,B.x)
b=B.x}}else b=B.x
else if(t.C.b(a))A.qb(a,b)
return new A.ae(a,b)},
vc(a,b){var s=new A.C($.x,b.i("C<0>"))
s.a=8
s.c=a
return s},
oT(a,b,c){var s,r,q,p={},o=p.a=a
while(s=o.a,(s&4)!==0){o=o.c
p.a=o}if(o===b){s=A.uV()
b.bx(new A.ae(new A.aO(!0,o,null,"Cannot complete a future with itself"),s))
return}r=b.a&1
s=o.a=s|r
if((s&24)===0){q=b.c
b.a=b.a&1|4
b.c=o
o.ee(q)
return}if(!c)if(b.c==null)o=(s&16)===0||r!==0
else o=!1
else o=!0
if(o){q=b.bb()
b.by(p.a)
A.cg(b,q)
return}b.a^=2
A.d1(null,null,b.b,new A.lG(p,b))},
cg(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g={},f=g.a=a
for(;;){s={}
r=f.a
q=(r&16)===0
p=!q
if(b==null){if(p&&(r&1)===0){f=f.c
A.hK(f.a,f.b)}return}s.a=b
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
if(r){A.hK(m.a,m.b)
return}j=$.x
if(j!==k)$.x=k
else j=null
f=f.c
if((f&15)===8)new A.lK(s,g,p).$0()
else if(q){if((f&1)!==0)new A.lJ(s,m).$0()}else if((f&2)!==0)new A.lI(g,s).$0()
if(j!=null)$.x=j
f=s.c
if(f instanceof A.C){r=s.a.$ti
r=r.i("G<2>").b(f)||!r.y[1].b(f)}else r=!1
if(r){i=s.a.b
if((f.a&24)!==0){h=i.c
i.c=null
b=i.bK(h)
i.a=f.a&30|i.a&1
i.c=f.c
g.a=f
continue}else A.oT(f,i,!0)
return}}i=s.a.b
h=i.c
i.c=null
b=i.bK(h)
f=s.b
r=s.c
if(!f){i.a=8
i.c=r}else{i.a=i.a&1|16
i.c=r}g.a=i
f=i}},
rj(a,b){if(t.W.b(a))return b.da(a)
if(t.bI.b(a))return a
throw A.a(A.cq(a,"onError",u.c))},
wE(){var s,r
for(s=$.d0;s!=null;s=$.d0){$.eJ=null
r=s.b
$.d0=r
if(r==null)$.eI=null
s.a.$0()}},
wR(){$.p5=!0
try{A.wE()}finally{$.eJ=null
$.p5=!1
if($.d0!=null)$.pn().$1(A.rt())}},
rq(a){var s=new A.h7(a),r=$.eI
if(r==null){$.d0=$.eI=s
if(!$.p5)$.pn().$1(A.rt())}else $.eI=r.b=s},
wM(a){var s,r,q,p=$.d0
if(p==null){A.rq(a)
$.eJ=$.eI
return}s=new A.h7(a)
r=$.eJ
if(r==null){s.b=p
$.d0=$.eJ=s}else{q=r.b
s.b=q
$.eJ=r.b=s
if(q==null)$.eI=s}},
rK(a){var s=null,r=$.x
if(B.h===r){A.d1(s,s,B.h,a)
return}A.d1(s,s,r,r.cS(a))},
yx(a){A.eL(a,"stream",t.K)
return new A.hv()},
cN(a,b){var s=null
return a?new A.et(s,s,b.i("et<0>")):new A.e0(s,s,b.i("e0<0>"))},
ro(a){return},
v9(a,b){if(b==null)b=A.x6()
if(t.da.b(b))return a.da(b)
if(t.d5.b(b))return b
throw A.a(A.aw("handleError callback must take either an Object (the error), or both an Object (the error) and a StackTrace.",null))},
wH(a,b){A.hK(a,b)},
wG(){},
aT(a,b){var s=$.x
if(s===B.h)return A.oR(a,b)
return A.oR(a,s.cS(b))},
v_(a,b){var s=$.x
if(s===B.h)return A.qn(a,b)
return A.qn(a,s.eK(b,t.p))},
hK(a,b){A.wM(new A.n9(a,b))},
rl(a,b,c,d){var s,r=$.x
if(r===c)return d.$0()
$.x=c
s=r
try{r=d.$0()
return r}finally{$.x=s}},
rm(a,b,c,d,e){var s,r=$.x
if(r===c)return d.$1(e)
$.x=c
s=r
try{r=d.$1(e)
return r}finally{$.x=s}},
wL(a,b,c,d,e,f){var s,r=$.x
if(r===c)return d.$2(e,f)
$.x=c
s=r
try{r=d.$2(e,f)
return r}finally{$.x=s}},
d1(a,b,c,d){if(B.h!==c){d=c.cS(d)
d=d}A.rq(d)},
lk:function lk(a){this.a=a},
lj:function lj(a,b,c){this.a=a
this.b=b
this.c=c},
ll:function ll(a){this.a=a},
lm:function lm(a){this.a=a},
eu:function eu(a){this.a=a
this.b=null
this.c=0},
ml:function ml(a,b){this.a=a
this.b=b},
mk:function mk(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
e_:function e_(a,b){this.a=a
this.b=!1
this.$ti=b},
my:function my(a){this.a=a},
mz:function mz(a){this.a=a},
nd:function nd(a){this.a=a},
hy:function hy(a){var _=this
_.a=a
_.e=_.d=_.c=_.b=null},
cY:function cY(a,b){this.a=a
this.$ti=b},
ae:function ae(a,b){this.a=a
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
mi:function mi(a,b){this.a=a
this.b=b},
mj:function mj(a){this.a=a},
e0:function e0(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.r=_.e=_.d=null
_.$ti=c},
js:function js(a,b,c){this.a=a
this.b=b
this.c=c},
jv:function jv(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ju:function ju(a,b,c,d,e,f){var _=this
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
lD:function lD(a,b){this.a=a
this.b=b},
lH:function lH(a,b){this.a=a
this.b=b},
lG:function lG(a,b){this.a=a
this.b=b},
lF:function lF(a,b){this.a=a
this.b=b},
lE:function lE(a,b){this.a=a
this.b=b},
lK:function lK(a,b,c){this.a=a
this.b=b
this.c=c},
lL:function lL(a,b){this.a=a
this.b=b},
lM:function lM(a){this.a=a},
lJ:function lJ(a,b){this.a=a
this.b=b},
lI:function lI(a,b){this.a=a
this.b=b},
h7:function h7(a){this.a=a
this.b=null},
cM:function cM(){},
kO:function kO(a,b){this.a=a
this.b=b},
kP:function kP(a,b){this.a=a
this.b=b},
e6:function e6(){},
e7:function e7(){},
bn:function bn(){},
lu:function lu(a){this.a=a},
er:function er(){},
hb:function hb(){},
e8:function e8(a){this.b=a
this.a=null},
lz:function lz(){},
hm:function hm(){this.a=0
this.c=this.b=null},
lY:function lY(a,b){this.a=a
this.b=b},
cT:function cT(a){this.a=1
this.b=a
this.c=null},
hv:function hv(){},
mv:function mv(){},
m9:function m9(){},
md:function md(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ma:function ma(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
mb:function mb(a,b){this.a=a
this.b=b},
mc:function mc(a,b,c){this.a=a
this.b=b
this.c=c},
n9:function n9(a,b){this.a=a
this.b=b},
oU(a,b){var s=a[b]
return s===a?null:s},
oW(a,b,c){if(c==null)a[b]=a
else a[b]=c},
oV(){var s=Object.create(null)
A.oW(s,"<non-identifier-key>",s)
delete s["<non-identifier-key>"]
return s},
ur(a,b){return new A.aE(a.i("@<0>").G(b).i("aE<1,2>"))},
a9(a,b,c){return A.rz(a,new A.aE(b.i("@<0>").G(c).i("aE<1,2>")))},
j(a,b){return new A.aE(a.i("@<0>").G(b).i("aE<1,2>"))},
ut(a){return new A.bp(a.i("bp<0>"))},
dz(a){return new A.bp(a.i("bp<0>"))},
oG(a,b){return A.xl(a,new A.bp(b.i("bp<0>")))},
oX(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
qA(a,b,c){var s=new A.cU(a,b,c.i("cU<0>"))
s.c=a.e
return s},
us(a,b,c){var s=A.ur(b,c)
a.I(0,new A.k2(s,b,c))
return s},
oI(a){var s,r
if(A.pf(a))return"{...}"
s=new A.a_("")
try{r={}
$.cn.push(a)
s.a+="{"
r.a=!0
a.I(0,new A.k6(r,s))
s.a+="}"}finally{$.cn.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
dB(a,b){return new A.dA(A.c6(A.uu(a),null,!1,b.i("0?")),b.i("dA<0>"))},
uu(a){if(a==null||a<8)return 8
else if((a&a-1)>>>0!==0)return A.uv(a)
return a},
uv(a){var s
a=(a<<1>>>0)-1
for(;;a=s){s=(a&a-1)>>>0
if(s===0)return a}},
ed:function ed(){},
lP:function lP(a){this.a=a},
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
lX:function lX(a){this.a=a
this.c=this.b=null},
cU:function cU(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
k2:function k2(a,b,c){this.a=a
this.b=b
this.c=c},
y:function y(){},
F:function F(){},
k5:function k5(a){this.a=a},
k6:function k6(a,b){this.a=a
this.b=b},
eg:function eg(a,b){this.a=a
this.$ti=b},
hl:function hl(a,b,c){var _=this
_.a=a
_.b=b
_.c=null
_.$ti=c},
hz:function hz(){},
dE:function dE(){},
bE:function bE(a,b){this.a=a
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
bg:function bg(){},
eo:function eo(){},
eB:function eB(){},
rh(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.Q(r)
q=A.W(String(s),null,null)
throw A.a(q)}q=A.mH(p)
return q},
mH(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.hi(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.mH(a[s])
return a},
vO(a,b,c){var s,r,q,p,o=c-b
if(o<=4096)s=$.tb()
else s=new Uint8Array(o)
for(r=J.at(a),q=0;q<o;++q){p=r.h(a,b+q)
if((p&255)!==p)p=255
s[q]=p}return s},
vN(a,b,c,d){var s=a?$.ta():$.t9()
if(s==null)return null
if(0===c&&d===b.length)return A.qU(s,b)
return A.qU(s,b.subarray(c,d))},
qU(a,b){var s,r
try{s=a.decode(b)
return s}catch(r){}return null},
pG(a,b,c,d,e,f){if(B.b.a7(f,4)!==0)throw A.a(A.W("Invalid base64 padding, padded length must be multiple of four, is "+f,a,c))
if(d+e!==f)throw A.a(A.W("Invalid base64 padding, '=' not at the end",a,b))
if(e>2)throw A.a(A.W("Invalid base64 padding, more than two '=' characters",a,b))},
v8(a,b,c,d,e,f,g,h){var s,r,q,p,o,n,m=h>>>2,l=3-(h&3)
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
if(p<0||p>255)break;++r}throw A.a(A.cq(b,"Not a byte value at index "+r+": 0x"+B.b.c9(b[r],16),null))},
q_(a,b,c){return new A.dw(a,b)},
wb(a){return a.dd()},
vd(a,b){return new A.lU(a,[],A.xc())},
ve(a,b,c){var s,r=new A.a_("")
A.qz(a,r,b,c)
s=r.a
return s.charCodeAt(0)==0?s:s},
qz(a,b,c,d){var s=A.vd(b,c)
s.cc(a)},
qV(a){switch(a){case 65:return"Missing extension byte"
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
lT:function lT(a){this.a=a},
hj:function hj(a){this.a=a},
ef:function ef(a,b,c){this.b=a
this.c=b
this.a=c},
mq:function mq(){},
mp:function mp(){},
id:function id(){},
ie:function ie(){},
ln:function ln(a){this.a=0
this.b=a},
lo:function lo(){},
mo:function mo(a,b){this.a=a
this.b=b},
it:function it(){},
lv:function lv(a){this.a=a},
eZ:function eZ(){},
hs:function hs(a,b,c){this.a=a
this.b=b
this.$ti=c},
f1:function f1(){},
df:function df(){},
hf:function hf(a,b){this.a=a
this.b=b},
j8:function j8(){},
dw:function dw(a,b){this.a=a
this.b=b},
fw:function fw(a,b){this.a=a
this.b=b},
jI:function jI(){},
jK:function jK(a){this.b=a},
lS:function lS(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=!1},
jJ:function jJ(a){this.a=a},
lV:function lV(){},
lW:function lW(a,b){this.a=a
this.b=b},
lU:function lU(a,b,c){this.c=a
this.a=b
this.b=c},
fV:function fV(){},
ly:function ly(a,b){this.a=a
this.b=b},
mf:function mf(a,b){this.a=a
this.b=b},
es:function es(){},
hC:function hC(a,b,c){this.a=a
this.b=b
this.c=c},
l9:function l9(){},
lb:function lb(){},
hB:function hB(a){this.b=this.a=0
this.c=a},
mr:function mr(a,b){var _=this
_.d=a
_.b=_.a=0
_.c=b},
la:function la(a){this.a=a},
eE:function eE(a){this.a=a
this.b=16
this.c=0},
hE:function hE(){},
co(a){var s=A.fO(a,null)
if(s!=null)return s
throw A.a(A.W(a,null,null))},
u8(a,b){a=A.X(a,new Error())
a.stack=b.j(0)
throw a},
c6(a,b,c,d){var s,r=c?J.ui(a,d):J.pX(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
uw(a,b,c){var s,r=A.c([],c.i("m<0>"))
for(s=J.ai(a);s.m();)r.push(s.gn())
r.$flags=1
return r},
aP(a,b){var s,r
if(Array.isArray(a))return A.c(a.slice(0),b.i("m<0>"))
s=A.c([],b.i("m<0>"))
for(r=J.ai(a);r.m();)s.push(r.gn())
return s},
oH(a,b){var s=A.uw(a,!1,b)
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
return A.qa(b>0||c<o?p.slice(b,c):p)}if(t.bm.b(a))return A.uX(a,b,c)
if(r)a=J.tH(a,c)
if(b>0)a=J.hT(a,b)
s=A.aP(a,t.S)
return A.qa(s)},
uW(a){return A.al(a)},
uX(a,b,c){var s=a.length
if(b>=s)return""
return A.uK(a,b,c==null||c>s?s:c)},
fR(a,b){return new A.fu(a,A.pZ(a,!1,!0,!1,b,""))},
qf(a,b,c){var s=J.ai(b)
if(!s.m())return a
if(c.length===0){do a+=A.d(s.gn())
while(s.m())}else{a+=A.d(s.gn())
while(s.m())a=a+c+A.d(s.gn())}return a},
qv(){var s,r,q=A.uF()
if(q==null)throw A.a(A.V("'Uri.base' is not supported"))
s=$.qu
if(s!=null&&q===$.qt)return s
r=A.oS(q)
$.qu=r
$.qt=q
return r},
qT(a,b,c,d){var s,r,q,p,o,n="0123456789ABCDEF"
if(c===B.l){s=$.t8()
s=s.b.test(b)}else s=!1
if(s)return b
r=B.C.aW(b)
for(s=r.length,q=0,p="";q<s;++q){o=r[q]
if(o<128&&(u.f.charCodeAt(o)&a)!==0)p+=A.al(o)
else p=d&&o===32?p+"+":p+"%"+n[o>>>4&15]+n[o&15]}return p.charCodeAt(0)==0?p:p},
uV(){return A.aL(new Error())},
tY(a,b,c,d,e,f,g,h,i){var s=A.uL(a,b,c,d,e,f,g,h,i)
if(s==null)return null
return new A.O(A.dg(s,h,i),h,i)},
oy(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=$.rQ().eY(a)
if(c!=null){s=new A.iQ()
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
j=new A.iR().$1(r[7])
i=B.b.V(j,1000)
h=r[8]!=null
if(h){g=r[9]
if(g!=null){f=g==="-"?-1:1
q=r[10]
q.toString
e=A.co(q)
l-=f*(s.$1(r[11])+60*e)}}d=A.tY(p,o,n,m,l,k,i,j%1000,h)
if(d==null)throw A.a(A.W("Time out of range",a,null))
return d}else throw A.a(A.W("Invalid date format",a,null))},
u_(a){var s,r
try{s=A.oy(a)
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
tZ(a){var s=Math.abs(a),r=a<0?"-":"+"
if(s>=1e5)return r+s
return r+"0"+s},
iP(a){if(a>=100)return""+a
if(a>=10)return"0"+a
return"00"+a},
b8(a){if(a>=10)return""+a
return"0"+a},
fb(a,b){return new A.aD(a+1000*b)},
u7(a,b){var s,r
for(s=0;s<4;++s){r=a[s]
if(r.b===b)return r}throw A.a(A.cq(b,"name","No enum value with that name"))},
fh(a){if(typeof a=="number"||A.hJ(a)||a==null)return J.A(a)
if(typeof a=="string")return JSON.stringify(a)
return A.q9(a)},
u9(a,b){A.eL(a,"error",t.K)
A.eL(b,"stackTrace",t.gm)
A.u8(a,b)},
bP(a){return new A.eT(a)},
aw(a,b){return new A.aO(!1,null,b,a)},
cq(a,b,c){return new A.aO(!0,a,b,c)},
i8(a,b){return a},
uM(a){var s=null
return new A.cK(s,s,!1,s,s,a)},
uN(a,b){return new A.cK(null,null,!0,a,b,"Value not in range")},
a5(a,b,c,d,e){return new A.cK(b,c,!0,a,d,"Invalid value")},
bf(a,b,c){if(0>a||a>c)throw A.a(A.a5(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.a(A.a5(b,a,c,"end",null))
return b}return c},
aF(a,b){if(a<0)throw A.a(A.a5(a,0,null,b,null))
return a},
fq(a,b,c,d,e){return new A.fp(b,!0,a,e,"Index out of range")},
V(a){return new A.dX(a)},
qr(a){return new A.fW(a)},
az(a){return new A.bj(a)},
T(a){return new A.f5(a)},
a8(a){return new A.ec(a)},
W(a,b,c){return new A.b_(a,b,c)},
uh(a,b,c){var s,r
if(A.pf(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.c([],t.s)
$.cn.push(a)
try{A.wD(a,s)}finally{$.cn.pop()}r=A.qf(b,s,", ")+c
return r.charCodeAt(0)==0?r:r},
fr(a,b,c){var s,r
if(A.pf(a))return b+"..."+c
s=new A.a_(b)
$.cn.push(a)
try{r=s
r.a=A.qf(r.a,a,", ")}finally{$.cn.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
wD(a,b){var s,r,q,p,o,n,m,l=a.gq(a),k=0,j=0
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
by(a,b,c,d){var s
if(B.i===c){s=J.av(a)
b=J.av(b)
return A.kR(A.bk(A.bk($.hP(),s),b))}if(B.i===d){s=J.av(a)
b=J.av(b)
c=J.av(c)
return A.kR(A.bk(A.bk(A.bk($.hP(),s),b),c))}s=J.av(a)
b=J.av(b)
c=J.av(c)
d=J.av(d)
d=A.kR(A.bk(A.bk(A.bk(A.bk($.hP(),s),b),c),d))
return d},
uD(a){var s,r,q=$.hP()
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.M)(a),++r)q=A.bk(q,J.av(a[r]))
return A.kR(q)},
nG(a){A.xQ(a)},
oS(a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=null,a4=a5.length
if(a4>=5){s=((a5.charCodeAt(4)^58)*3|a5.charCodeAt(0)^100|a5.charCodeAt(1)^97|a5.charCodeAt(2)^116|a5.charCodeAt(3)^97)>>>0
if(s===0)return A.qs(a4<a4?B.a.p(a5,0,a4):a5,5,a3).gfv()
else if(s===32)return A.qs(B.a.p(a5,5,a4),0,a3).gfv()}r=A.c6(8,0,!1,t.S)
r[0]=0
r[1]=-1
r[2]=-1
r[7]=-1
r[3]=0
r[4]=0
r[5]=a4
r[6]=a4
if(A.rp(a5,0,a4,0,r)>=14)r[7]=a4
q=r[1]
if(q>=0)if(A.rp(a5,0,q,20,r)===20)r[7]=q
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
n=e}j="https"}k=!h}}}}if(k)return new A.ht(a4<a5.length?B.a.p(a5,0,a4):a5,q,p,o,n,m,l,j)
if(j==null)if(q>0)j=A.vH(a5,0,q)
else{if(q===0)A.cZ(a5,0,"Invalid empty scheme")
j=""}d=a3
if(p>0){c=q+3
b=c<p?A.vI(a5,c,p-1):""
a=A.vD(a5,p,o,!1)
i=o+1
if(i<n){a0=A.fO(B.a.p(a5,i,n),a3)
d=A.vF(a0==null?A.ao(A.W("Invalid port",a5,i)):a0,j)}}else{a=a3
b=""}a1=A.vE(a5,n,m,a3,j,a!=null)
a2=m<l?A.vG(a5,m+1,l,a3):a3
return A.vy(j,b,a,d,a1,a2,l<a4?A.vC(a5,l+1,a4):a3)},
v3(a){return A.mn(a,0,a.length,B.l,!1)},
qx(a){var s=t.N
return B.c.ka(A.c(a.split("&"),t.s),A.j(s,s),new A.l8(B.l))},
h_(a,b,c){throw A.a(A.W("Illegal IPv4 address, "+a,b,c))},
v0(a,b,c,d,e){var s,r,q,p,o,n,m,l,k="invalid character"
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
v1(a,b,c){var s
if(b===c)throw A.a(A.W("Empty IP address",a,b))
if(a.charCodeAt(b)===118){s=A.v2(a,b,c)
if(s!=null)throw A.a(s)
return!1}A.qw(a,b,c)
return!0},
v2(a,b,c){var s,r,q,p,o="Missing hex-digit in IPvFuture address";++b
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
qw(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a="an address must contain at most 8 parts",a0=new A.l7(a1)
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
continue}a0.$2("an IPv6 part can contain a maximum of 4 hex digits",o)}if(p>o){if(l===46){if(m){if(q<=6){A.v0(a1,o,a3,s,q*2)
q+=2
p=a3
break}a0.$2(a,o)}break}g=q*2
s[g]=B.b.bL(n,8)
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
B.k.k6(s,c,b,0)}}return s},
vy(a,b,c,d,e,f,g){return new A.eC(a,b,c,d,e,f,g)},
qN(a){if(a==="http")return 80
if(a==="https")return 443
return 0},
cZ(a,b,c){throw A.a(A.W(c,a,b))},
vF(a,b){var s=A.qN(b)
if(a===s)return null
return a},
vD(a,b,c,d){var s,r,q,p,o,n,m,l
if(b===c)return""
if(a.charCodeAt(b)===91){s=c-1
if(a.charCodeAt(s)!==93)A.cZ(a,b,"Missing end `]` to match `[` in host")
r=b+1
q=""
if(a.charCodeAt(r)!==118){p=A.vA(a,r,s)
if(p<s){o=p+1
q=A.qS(a,B.a.P(a,"25",o)?p+3:o,s,"%25")}s=p}n=A.v1(a,r,s)
m=B.a.p(a,r,s)
return"["+(n?m.toLowerCase():m)+q+"]"}for(l=b;l<c;++l)if(a.charCodeAt(l)===58){s=B.a.aX(a,"%",b)
s=s>=b&&s<c?s:c
if(s<c){o=s+1
q=A.qS(a,B.a.P(a,"25",o)?s+3:o,c,"%25")}else q=""
A.qw(a,b,s)
return"["+B.a.p(a,b,s)+q+"]"}return A.vK(a,b,c)},
vA(a,b,c){var s=B.a.aX(a,"%",b)
return s>=b&&s<c?s:c},
qS(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=d!==""?new A.a_(d):null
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
vK(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=u.f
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
vH(a,b,c){var s,r,q
if(b===c)return""
if(!A.qP(a.charCodeAt(b)))A.cZ(a,b,"Scheme not starting with alphabetic character")
for(s=b,r=!1;s<c;++s){q=a.charCodeAt(s)
if(!(q<128&&(u.f.charCodeAt(q)&8)!==0))A.cZ(a,s,"Illegal scheme character")
if(65<=q&&q<=90)r=!0}a=B.a.p(a,b,c)
return A.vz(r?a.toLowerCase():a)},
vz(a){if(a==="http")return"http"
if(a==="file")return"file"
if(a==="https")return"https"
if(a==="package")return"package"
return a},
vI(a,b,c){return A.eD(a,b,c,16,!1,!1)},
vE(a,b,c,d,e,f){var s=e==="file",r=s||f,q=A.eD(a,b,c,128,!0,!0)
if(q.length===0){if(s)return"/"}else if(r&&!B.a.E(q,"/"))q="/"+q
return A.vJ(q,e,f)},
vJ(a,b,c){var s=b.length===0
if(s&&!c&&!B.a.E(a,"/")&&!B.a.E(a,"\\"))return A.vL(a,!s||c)
return A.vM(a)},
vG(a,b,c,d){return A.eD(a,b,c,256,!0,!1)},
vC(a,b,c){return A.eD(a,b,c,256,!0,!1)},
p0(a,b,c){var s,r,q,p,o,n=b+2
if(n>=a.length)return"%"
s=a.charCodeAt(b+1)
r=a.charCodeAt(n)
q=A.nr(s)
p=A.nr(r)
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
for(p=0;--q,q>=0;r=128){o=B.b.j2(a,6*q)&63|r
s[p]=37
s[p+1]=n.charCodeAt(o>>>4)
s[p+2]=n.charCodeAt(o&15)
p+=3}}return A.qg(s,0,null)},
eD(a,b,c,d,e,f){var s=A.qR(a,b,c,d,e,f)
return s==null?B.a.p(a,b,c):s},
qR(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=null,i=u.f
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
qQ(a){if(B.a.E(a,"."))return!0
return B.a.bZ(a,"/.")!==-1},
vM(a){var s,r,q,p,o,n
if(!A.qQ(a))return a
s=A.c([],t.s)
for(r=a.split("/"),q=r.length,p=!1,o=0;o<q;++o){n=r[o]
if(n===".."){if(s.length!==0){s.pop()
if(s.length===0)s.push("")}p=!0}else{p="."===n
if(!p)s.push(n)}}if(p)s.push("")
return B.c.ag(s,"/")},
vL(a,b){var s,r,q,p,o,n
if(!A.qQ(a))return!b?A.qO(a):a
s=A.c([],t.s)
for(r=a.split("/"),q=r.length,p=!1,o=0;o<q;++o){n=r[o]
if(".."===n){if(s.length!==0&&B.c.gd5(s)!=="..")s.pop()
else s.push("..")
p=!0}else{p="."===n
if(!p)s.push(n.length===0&&s.length===0?"./":n)}}if(s.length===0)return"./"
if(p)s.push("")
if(!b)s[0]=A.qO(s[0])
return B.c.ag(s,"/")},
qO(a){var s,r,q=a.length
if(q>=2&&A.qP(a.charCodeAt(0)))for(s=1;s<q;++s){r=a.charCodeAt(s)
if(r===58)return B.a.p(a,0,s)+"%3A"+B.a.R(a,s+1)
if(r>127||(u.f.charCodeAt(r)&8)===0)break}return a},
vB(a,b){var s,r,q
for(s=0,r=0;r<2;++r){q=a.charCodeAt(b+r)
if(48<=q&&q<=57)s=s*16+q-48
else{q|=32
if(97<=q&&q<=102)s=s*16+q-87
else throw A.a(A.aw("Invalid URL encoding",null))}}return s},
mn(a,b,c,d,e){var s,r,q,p,o=b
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
p.push(A.vB(a,o+1))
o+=2}else if(e&&r===43)p.push(32)
else p.push(r)}}return d.aF(p)},
qP(a){var s=a|32
return 97<=s&&s<=122},
qs(a,b,c){var s,r,q,p,o,n,m,l,k="Invalid MIME type",j=A.c([b-1],t.t)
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
if((j.length&1)===1)a=B.ak.ks(a,m,s)
else{l=A.qR(a,m,s,256,!0,!1)
if(l!=null)a=B.a.b2(a,m,s,l)}return new A.l6(a,j,c)},
rp(a,b,c,d,e){var s,r,q
for(s=b;s<c;++s){r=a.charCodeAt(s)^96
if(r>95)r=31
q='\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe3\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x0e\x03\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xea\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\n\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xeb\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\xeb\xeb\xeb\x8b\xeb\xeb\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\xeb\x83\xeb\xeb\x8b\xeb\x8b\xeb\xcd\x8b\xeb\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x92\x83\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\xeb\x8b\xeb\x8b\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xebD\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x12D\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\xe5\xe5\xe5\x05\xe5D\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe8\x8a\xe5\xe5\x05\xe5\x05\xe5\xcd\x05\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x8a\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05f\x05\xe5\x05\xe5\xac\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\xe5\xe5\xe5\x05\xe5D\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\x8a\xe5\xe5\x05\xe5\x05\xe5\xcd\x05\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x8a\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05f\x05\xe5\x05\xe5\xac\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7D\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\xe7\xe7\xe7\xe7\xe7\xe7\xcd\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\xe7\x07\x07\x07\x07\x07\x07\x07\x07\x07\xe7\xe7\xe7\xe7\xe7\xac\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7D\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\xe7\xe7\xe7\xe7\xe7\xe7\xcd\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\x07\x07\x07\x07\x07\x07\x07\x07\x07\x07\xe7\xe7\xe7\xe7\xe7\xac\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\x05\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x10\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x12\n\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\v\n\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xec\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\xec\xec\xec\f\xec\xec\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\xec\xec\xec\xec\f\xec\f\xec\xcd\f\xec\f\f\f\f\f\f\f\f\f\xec\f\f\f\f\f\f\f\f\f\f\xec\f\xec\f\xec\f\xed\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\xed\xed\xed\r\xed\xed\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\xed\xed\xed\xed\r\xed\r\xed\xed\r\xed\r\r\r\r\r\r\r\r\r\xed\r\r\r\r\r\r\r\r\r\r\xed\r\xed\r\xed\r\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xea\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x0f\xea\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe9\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\t\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x11\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xe9\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\v\t\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x13\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\v\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xf5\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\x15\xf5\x15\x15\xf5\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\xf5\xf5\xf5\xf5\xf5\xf5'.charCodeAt(d*96+r)
d=q&31
e[q>>>5]=s}return d},
O:function O(a,b,c){this.a=a
this.b=b
this.c=c},
iQ:function iQ(){},
iR:function iR(){},
aD:function aD(a){this.a=a},
lB:function lB(){},
J:function J(){},
eT:function eT(a){this.a=a},
bl:function bl(){},
aO:function aO(a,b,c,d){var _=this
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
bj:function bj(a){this.a=a},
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
n:function n(){},
hx:function hx(){},
a_:function a_(a){this.a=a},
l8:function l8(a){this.a=a},
l7:function l7(a){this.a=a},
eC:function eC(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.z=_.y=_.x=_.w=$},
l6:function l6(a,b,c){this.a=a
this.b=b
this.c=c},
ht:function ht(a,b,c,d,e,f,g,h){var _=this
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
bA:function bA(){},
c1(a,b){var s,r,q,p,o
if(b.length===0)return!1
s=b.split(".")
r=v.G
for(q=s.length,p=0;p<q;++p,r=o){o=r[s[p]]
A.qZ(o)
if(o==null)return!1}return a instanceof t.L.a(r)},
ki:function ki(a){this.a=a},
aJ(a){var s
if(typeof a=="function")throw A.a(A.aw("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d){return b(c,d,arguments.length)}}(A.r_,a)
s[$.eP()]=a
return s},
p3(a){var s
if(typeof a=="function")throw A.a(A.aw("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d,e){return b(c,d,e,arguments.length)}}(A.w3,a)
s[$.eP()]=a
return s},
w2(a){return a.$0()},
r_(a,b,c){if(c>=1)return a.$1(b)
return a.$0()},
w3(a,b,c,d){if(d>=2)return a.$2(b,c)
if(d===1)return a.$1(b)
return a.$0()},
rg(a){return a==null||A.hJ(a)||typeof a=="number"||typeof a=="string"||t.gj.b(a)||t.gc.b(a)||t.go.b(a)||t.dQ.b(a)||t.h7.b(a)||t.an.b(a)||t.bv.b(a)||t.h4.b(a)||t.gN.b(a)||t.A.b(a)||t.fd.b(a)},
a0(a){if(A.rg(a))return a
return new A.nz(new A.ee(t.hg)).$1(a)},
b3(a,b){return a[b]},
w4(a,b,c,d){return a[b](c,d)},
x7(a,b){var s,r
if(b==null)return new a()
if(b instanceof Array)switch(b.length){case 0:return new a()
case 1:return new a(b[0])
case 2:return new a(b[0],b[1])
case 3:return new a(b[0],b[1],b[2])
case 4:return new a(b[0],b[1],b[2],b[3])}s=[null]
B.c.aS(s,b)
r=a.bind.apply(a,s)
String(r)
return new r()},
d6(a,b){var s=new A.C($.x,b.i("C<0>")),r=new A.aA(s,b.i("aA<0>"))
a.then(A.d4(new A.nH(r),1),A.d4(new A.nI(r),1))
return s},
nz:function nz(a){this.a=a},
nH:function nH(a){this.a=a},
nI:function nI(a){this.a=a},
lQ:function lQ(){},
fe:function fe(){},
uT(a,b){return new A.bh(a,b)},
q4(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1){return new A.cb(b1,l,m)},
hu:function hu(a,b,c){this.a=a
this.b=b
this.c=c},
ce:function ce(a,b){this.a=a
this.c=b},
iC:function iC(a){this.a=a},
iD:function iD(){},
fI:function fI(){},
cH:function cH(a,b){this.a=a
this.b=b},
bh:function bh(a,b){this.a=a
this.b=b},
dx:function dx(a,b){this.a=a
this.b=b},
jM:function jM(a,b){this.a=a
this.b=b},
aq:function aq(a,b,c,d,e){var _=this
_.b=a
_.d=b
_.e=c
_.f=d
_.r=e},
jL:function jL(){},
kn:function kn(){},
b6:function b6(a,b){this.a=a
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
be:function be(a,b){this.a=a
this.b=b},
bz:function bz(a,b){this.a=a
this.b=b},
dN:function dN(a,b){this.a=a
this.b=b},
cb:function cb(a,b,c){this.a=a
this.x=b
this.y=c},
cI:function cI(){},
iX:function iX(){},
eW:function eW(a,b){this.a=a
this.b=b},
ne(a,b){var s=0,r=A.t(t.H),q,p,o
var $async$ne=A.u(function(c,d){if(c===1)return A.p(d,r)
for(;;)switch(s){case 0:q=new A.i0(new A.nf(),new A.ng(a,b))
p=v.G._flutter
o=p==null?null:p.loader
s=o==null||!("didCreateEngineInitializer" in o)?2:4
break
case 2:s=5
return A.i(q.aU(),$async$ne)
case 5:s=3
break
case 4:o.didCreateEngineInitializer(q.kB())
case 3:return A.q(null,r)}})
return A.r($async$ne,r)},
i9:function i9(a){this.b=a},
dc:function dc(a,b){this.a=a
this.b=b},
bd:function bd(a,b){this.a=a
this.b=b},
is:function is(){this.f=this.d=this.b=$},
nf:function nf(){},
ng:function ng(a,b){this.a=a
this.b=b},
kW:function kW(){},
xy(){var s,r=A.c([],t.P),q=new A.S(r)
q.fQ(1)
s=new A.h3()
if(!B.c.t(r,s))r.push(s)
$.d8().a.l(0,A.as(t.en),q)
$.B=q
new A.j2().au().bR(new A.nD())},
nD:function nD(){},
j2:function j2(){var _=this
_.c=_.b=_.a=$
_.d="Trellis"
_.f=_.e=!1},
j3:function j3(a,b){this.a=a
this.b=b},
j4:function j4(){},
j5:function j5(a){this.a=a},
j6:function j6(a){this.a=a},
j7:function j7(a,b){this.a=a
this.b=b},
S:function S(a){this.a=1
this.b=a},
kC:function kC(a,b){this.a=a
this.b=b},
ib:function ib(a){this.a=a
this.b=null},
ic:function ic(a){this.a=a},
tJ(a){var s=t.N,r=t.af
s=new A.ig(a,A.j(s,t.l),A.j(s,r),A.j(s,r),A.j(s,t.al),A.j(s,t.fE),A.j(s,t.z),A.j(t.m,s),A.dz(s),A.dz(s),B.aw)
s.h4(a,!0,!0)
return s},
ig:function ig(a,b,c,d,e,f,g,h,i,j,k){var _=this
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
im:function im(a){this.a=a},
ip:function ip(){},
io:function io(){},
iq:function iq(){},
ij:function ij(a){this.a=a},
il:function il(a){this.a=a},
ik:function ik(a,b){this.a=a
this.b=b},
ii:function ii(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ih:function ih(a){this.a=a},
ir:function ir(a){this.a=a},
iT:function iT(a){this.a=a
this.b=!1},
iU:function iU(a){this.a=a},
fa:function fa(){var _=this
_.a=$
_.d=_.c=_.b=null},
kI:function kI(a){this.a=a},
cL:function cL(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kD:function kD(a,b){this.a=a
this.b=b},
k3:function k3(a,b){this.a=a
this.b=b},
dD:function dD(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
wt(a){var s
if(a.length!==0){s=new A.bV(a)
s=s.d_(s,new A.mY())}else s=!1
return s},
wU(a){if(a==null||J.k(a,!1))return!1
if(typeof a=="string")return a.length!==0
if(t.j.b(a))return J.hS(a)
if(t.f.b(a))return a.gF(a)
if(typeof a=="number")return a!==0
return!0},
p6(a){if(a==null)return""
if(typeof a=="string")return a
return J.A(a)},
bo:function bo(a,b){this.a=a
this.b=b},
mY:function mY(){},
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
hr:function hr(a){this.a=a},
p8(a,b){var s,r,q,p,o,n,m,l,k=J.A(a)
if(J.pC(k,"429"))return"Too many attempts \u2014 please wait a minute and try again."
s=J.tC(k,"{")
if(s>=0)try{r=t.a.a(B.e.X(J.tG(k,s),null))
n=J.a2(r,"message")
q=n==null?J.a2(r,"error"):n
if(typeof q=="string"&&q.length!==0)return q
p=J.a2(r,"errors")
if(t.f.b(p)){m=p
m=m.gF(m)}else m=!1
if(m){m=p.gad()
o=m.gT(m)
if(t.j.b(o)&&J.hS(o)&&typeof J.hR(o)=="string"){m=A.aH(J.hR(o))
return m}if(typeof o=="string"&&o.length!==0)return o}}catch(l){}return b},
l5:function l5(a){this.a=a},
bu:function bu(a,b,c){var _=this
_.a=a
_.e=_.d=_.c=_.b=null
_.f=0
_.r=b
_.w=c},
i_:function i_(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
hX:function hX(a,b,c){this.a=a
this.b=b
this.c=c},
hY:function hY(a,b){this.a=a
this.b=b},
hZ:function hZ(a,b){this.a=a
this.b=b},
hW:function hW(a,b){this.a=a
this.b=b},
hh:function hh(a,b){this.a=a
this.b=b},
h3:function h3(){this.a=$},
xS(a,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d="password",c=A.bN("Account","member-account"),b=c.querySelector(".trellis-member-card-body")
if(b==null)b=A.ab(b)
s=new A.nN(b)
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
s===$&&A.I()
s.f.l(0,"profile",new A.nL(q,n,m,b,j))
A.ar(g,"click",new A.nM(g,f,e,n,m,i,j),!1)
return c},
nN:function nN(a){this.a=a},
nL:function nL(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
nM:function nM(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
xT(a){var s,r,q,p
if(a===B.a1)return A.wJ()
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
wJ(){var s,r,q,p,o,n=v.G,m=n.document.createElement("div")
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
A.ar(p,"click",new A.n7(m),!1)
r.append(p)
s.append(r)
o=n.document.createElement("div")
o.className="login-modal-body"
o.append(A.p1(!1))
s.append(o)
m.append(s)
A.ar(m,"click",new A.n8(m),!1)
return m},
d_(a){a.setAttribute("autocomplete","off")
a.readOnly=!0
a.addEventListener("focusin",A.aJ(new A.mw(a)))},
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
A.ar(k,"click",new A.mI(d,a),!1)
d.append(k)
j=e.document.createElement("a")
j.href="#"
j.textContent="Email me a sign-in link"
j.className="login-toggle-link"
A.ar(j,"click",new A.mJ(d,a),!1)
d.append(j)
A.ar(d,"submit",new A.mK(q,n,m,a,l),!1)
return d},
w9(a){var s,r,q,p,o,n,m,l="magic-page-email",k="magic-email",j=v.G,i=j.document.createElement("form"),h=a?"magic-page-form":"magic-form"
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
A.ar(m,"click",new A.mL(i,a),!1)
i.append(m)
A.ar(i,"submit",new A.mM(q,p,o,a,n),!1)
return i},
wa(a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d="register-page-name",c="register-name",b="register-page-email",a="register-email",a0="register-page-password",a1="register-password",a2="register-page-password-confirm",a3="register-password-confirm",a4=v.G,a5=a4.document.createElement("form"),a6=a7?"register-page-form":"register-form"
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
A.ar(e,"click",new A.mN(a5,a7),!1)
a5.append(e)
A.ar(a5,"submit",new A.mO(q,n,k,h,g,a7,f),!1)
return a5},
na(a,b,c){var s,r=a.parentNode
if(r==null)return
a.remove()
A:{if("register"===c){s=A.wa(b)
break A}if("magic"===c){s=A.w9(b)
break A}s=A.p1(b)
break A}r.appendChild(s)},
ri(){var s,r,q=A.qv().gfj().h(0,"next")
if(q!=null&&B.a.E(q,"/")&&!B.a.E(q,"//"))return q
s=v.G.window
r=s.__trellisPostAuthNext
s.__trellisPostAuthNext=null
if(typeof r=="string")if(B.a.E(r,"/")&&!B.a.E(r,"//"))return r
return"/dashboard"},
wj(a,b,c,d,e){var s,r=null,q=$.B;(q==null?$.B=new A.S(A.c([],t.P)):q).aY("User action: login_attempt",r,r,r)
e.disabled=!0
s=v.G.document.querySelector('meta[name="api-url"]')
if(s==null)s=A.ab(s)
new A.bu(s.content,new A.O(A.dg(0,0,!1),0,!1),A.dB(r,t.u)).av("/auth/login",A.a9(["email",a,"password",b],t.N,t.z)).ai(new A.mR(d,e,c),t.b).bR(new A.mS(e,c))},
wk(a,b,c,d,e){var s,r=null,q=$.B;(q==null?$.B=new A.S(A.c([],t.P)):q).aY("User action: magic_link_request",r,r,r)
e.disabled=!0
b.style.display="none"
c.style.display="none"
s=v.G.document.querySelector('meta[name="api-url"]')
if(s==null)s=A.ab(s)
new A.bu(s.content,new A.O(A.dg(0,0,!1),0,!1),A.dB(r,t.u)).av("/auth/magic-link",A.a9(["email",a],t.N,t.z)).ai(new A.mT(e,c),t.b).bR(new A.mU(e,b))},
wl(a,b,c,d,e,f,g){var s,r=null,q=$.B;(q==null?$.B=new A.S(A.c([],t.P)):q).aY("User action: register_attempt",r,r,r)
if(c!==d){e.textContent="Passwords do not match"
e.style.display="block"
return}g.disabled=!0
s=v.G.document.querySelector('meta[name="api-url"]')
if(s==null)s=A.ab(s)
new A.bu(s.content,new A.O(A.dg(0,0,!1),0,!1),A.dB(r,t.u)).av("/auth/register",A.a9(["name",a,"email",b,"password",c,"password_confirmation",d],t.N,t.z)).ai(new A.mV(f,e,g),t.b).bR(new A.mW(e,g))},
k4:function k4(a,b){this.a=a
this.b=b},
n7:function n7(a){this.a=a},
n8:function n8(a){this.a=a},
mw:function mw(a){this.a=a},
mI:function mI(a,b){this.a=a
this.b=b},
mJ:function mJ(a,b){this.a=a
this.b=b},
mK:function mK(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
mL:function mL(a,b){this.a=a
this.b=b},
mM:function mM(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
mN:function mN(a,b){this.a=a
this.b=b},
mO:function mO(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
mR:function mR(a,b,c){this.a=a
this.b=b
this.c=c},
mS:function mS(a,b){this.a=a
this.b=b},
mT:function mT(a,b){this.a=a
this.b=b},
mU:function mU(a,b){this.a=a
this.b=b},
mV:function mV(a,b,c){this.a=a
this.b=b
this.c=c},
mW:function mW(a,b){this.a=a
this.b=b},
xU(a,b){var s,r,q,p,o,n,m="appointments",l=A.bN("Appointments","member-appointments"),k=l.querySelector(".trellis-member-card-body")
if(k==null)k=A.ab(k)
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
n===$&&A.I()
n.f.l(0,m,new A.nR(new A.bb(A.xA(),r,A.j(s,t.m),A.j(s,s)),q,p))
return l},
vX(a){var s,r=v.G,q=r.document.createElement("div")
q.className="trellis-member-row-item"
s=r.document.createElement("span")
s.className="trellis-member-row-value"
s.textContent=A.rb(a)
q.appendChild(s)
return q},
rb(a){var s,r,q,p,o=a.h(0,"service_name"),n=J.A(o==null?"Appointment":o),m=A.wZ(a.h(0,"starts_at"))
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
wZ(a){var s,r,q,p
if(typeof a!="string"||a.length===0)return""
s=A.u_(a)
if(s==null)return""
r=s.ft()
q=B.a.b0(B.b.j(A.oL(r)),2,"0")
p=B.a.b0(B.b.j(A.oM(r)),2,"0")
return""+A.dO(r)+"-"+B.a.b0(B.b.j(A.kt(r)),2,"0")+"-"+B.a.b0(B.b.j(A.ks(r)),2,"0")+" "+q+":"+p},
nR:function nR(a,b,c){this.a=a
this.b=b
this.c=c},
nO:function nO(){},
nP:function nP(){},
nQ:function nQ(){},
xV(a,b){var s,r,q,p,o,n,m,l,k="notifications",j="messages",i="appointments",h="orders",g="village_standing",f=A.bN("Welcome","member-home"),e=f.querySelector(".trellis-member-card-body")
if(e==null)e=A.ab(e)
s=v.G
r=s.document.createElement("p")
r.className="trellis-member-hello"
e.appendChild(r)
A.au(r,"\u2026")
q=s.document.createElement("div")
q.className="trellis-member-chips"
e.appendChild(q)
s=new A.nU(q)
p=s.$2(k,"unread")
o=s.$2(j,"conversations")
n=s.$2(i,i)
m=s.$2(h,h)
l=s.$2(g,"village")
s=new A.o0($.aC())
s.$2("profile",new A.nV(r))
s.$2(k,new A.nW(p))
s.$2(j,new A.nX(o))
s.$2(i,new A.nY(n))
s.$2(h,new A.nZ(m))
s.$2(g,new A.o_(l))
return f},
wr(a){var s,r
if(a.length===0)return!1
try{s=A.rG(a).f6(new A.O(Date.now(),0,!1).df())
return s}catch(r){return!1}},
nU:function nU(a){this.a=a},
o0:function o0(a){this.a=a},
nV:function nV(a){this.a=a},
nW:function nW(a){this.a=a},
nX:function nX(a){this.a=a},
nY:function nY(a){this.a=a},
nS:function nS(){},
nT:function nT(){},
nZ:function nZ(a){this.a=a},
o_:function o_(a){this.a=a},
xW(a,b){var s,r,q,p,o,n="messages",m=A.bN("Messages","member-messages"),l=m.querySelector(".trellis-member-card-body")
if(l==null)l=A.ab(l)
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
o===$&&A.I()
o.f.l(0,n,new A.o4(new A.bb(A.xD(),r,A.j(s,t.m),A.j(s,s)),q))
return m},
vY(a){var s,r,q=v.G,p=q.document.createElement("div")
p.className="trellis-member-row-item"
s=a.h(0,"unread_count")
if(A.hG(s==null?0:s)>0)p.classList.add("is-unread")
r=q.document.createElement("span")
r.className="trellis-member-row-value"
r.textContent=A.rc(a)
p.appendChild(r)
return p},
rc(a){var s,r,q,p,o=a.h(0,"with_name")
if(o==null)o=a.h(0,"title")
s=J.A(o==null?"Conversation":o)
o=a.h(0,"unread_count")
r=A.hG(o==null?0:o)
q=A.nK(A.aI(a.h(0,"last_message_at")))
p=r>0?" \xb7 "+A.d(r)+" unread":""
return q.length===0?s+p:s+q+p},
o4:function o4(a,b){this.a=a
this.b=b},
o1:function o1(){},
o2:function o2(){},
o3:function o3(){},
xX(a,b){var s,r,q,p,o,n,m="notifications",l=A.bN("Notifications","member-notifications"),k=l.querySelector(".trellis-member-card-body")
if(k==null)k=A.ab(k)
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
n===$&&A.I()
n.f.l(0,m,new A.o8(new A.bb(A.xF(),r,A.j(s,t.m),A.j(s,s)),q,p))
A.ar(p,"click",new A.o9(o),!1)
return l},
vZ(a){var s,r,q,p,o=v.G,n=o.document.createElement("div")
n.className="trellis-member-row-item is-unread"
s=o.document.createElement("span")
s.className="trellis-member-row-value"
s.textContent=A.re(a)
n.appendChild(s)
r=a.h(0,"id")
q=A.d(r==null?"":r)
if(a.h(0,"read_at")==null&&q.length!==0){p=o.document.createElement("button")
p.type="button"
p.className="trellis-member-row-action"
p.textContent="Mark read"
A.ar(p,"click",new A.mB($.aC().gaV(),q),!1)
n.appendChild(p)}return n},
re(a){var s,r,q=a.h(0,"title")
if(q==null)q=a.h(0,"body")
s=J.A(q==null?"Notification":q)
r=A.nK(A.aI(a.h(0,"created_at")))
return r.length===0?s:s+" \xb7 "+r},
o8:function o8(a,b,c){this.a=a
this.b=b
this.c=c},
o5:function o5(){},
o6:function o6(){},
o7:function o7(){},
o9:function o9(a){this.a=a},
mB:function mB(a,b){this.a=a
this.b=b},
xY(a,b){var s,r,q,p,o,n=A.bN("Orders","member-orders"),m=n.querySelector(".trellis-member-card-body")
if(m==null)m=A.ab(m)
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
o===$&&A.I()
o.f.l(0,"orders",new A.od(new A.bb(A.xH(),r,A.j(s,t.m),A.j(s,s)),q))
return n},
w_(a){var s,r=v.G,q=r.document.createElement("div")
q.className="trellis-member-row-item"
s=r.document.createElement("span")
s.className="trellis-member-row-value"
s.textContent=A.ra(a)
q.appendChild(s)
return q},
ra(a){var s,r,q=a.h(0,"id"),p=a.h(0,"status"),o=J.A(p==null?"":p),n=a.h(0,"total_cents")
if(n==null)n=a.h(0,"total")
p=a.h(0,"created_at")
s=A.wY(p==null?a.h(0,"created"):p)
r=A.c([q!=null?"Order #"+A.d(q):"Order"],t.s)
if(o.length!==0)r.push(o)
if(typeof n=="number"&&n>0)r.push("$"+B.d.az(n/100,2))
if(s.length!==0)r.push(s)
return B.c.ag(r," \xb7 ")},
wY(a){if(typeof a!="string"||a.length===0)return""
return A.nK(a)},
od:function od(a,b){this.a=a
this.b=b},
oa:function oa(){},
ob:function ob(){},
oc:function oc(){},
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
au(a,b){if($.rr.h(0,a)===b)return
if(!J.k(a.textContent,b))a.textContent=b
$.rr.l(0,a,b)},
rN(a,b){var s=a.ownerDocument
if(J.k(s==null?null:s.activeElement,a))return
if(!J.k(a.value,b))a.value=b},
bL(a){var s=v.G.document.createElement("span")
s.hidden=!0
s.setAttribute("data-bind",a)
return s},
nK(a){var s,r,q,p,o=36e8
if(a==null||a.length===0)return""
s=A.rG(a)
r=new A.O(Date.now(),0,!1).df().aG(s).a
if(r<0){r=0-r
q=B.b.V(r,6e7)
if(q<60)return"in "+q+"m"
r=B.b.V(r,o)
if(r<24)return"in "+r+"h"
return"in "+B.d.eZ(r/24)+"d"}q=B.b.V(r,6e7)
if(q<1)return"just now"
if(q<60)return""+q+"m ago"
q=B.b.V(r,o)
if(q<24)return""+q+"h ago"
r=B.b.V(r,864e8)
if(r<7)return""+r+"d ago"
p=A.oy(B.a.p(s.ft().fs(),0,10)+"T00:00:00Z")
return B.bk[A.uH(p)-1]+" "+B.aN[A.kt(p)-1]+" "+A.ks(p)},
bb:function bb(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ka:function ka(a,b){this.a=a
this.b=b},
xZ(a,b){var s,r,q,p,o,n="sessions",m=A.bN("Sessions","member-sessions"),l=m.querySelector(".trellis-member-card-body")
if(l==null)l=A.ab(l)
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
o===$&&A.I()
o.f.l(0,n,new A.oh(new A.bb(A.xJ(),r,A.j(s,t.m),A.j(s,s)),q))
return m},
w0(a){var s,r,q=v.G,p=q.document.createElement("div")
p.className="trellis-member-row-item"
if(J.k(a.h(0,"current"),!0))p.classList.add("is-current")
s=q.document.createElement("span")
s.className="trellis-member-row-value"
s.textContent=A.rd(a)
p.appendChild(s)
if(!J.k(a.h(0,"current"),!0)){r=q.document.createElement("button")
r.type="button"
r.className="trellis-member-row-action trellis-member-row-action--danger"
r.textContent="Revoke"
q=a.h(0,"id")
A.ar(r,"click",new A.mA(r,J.A(q==null?0:q)),!1)
p.appendChild(r)}return p},
rd(a){var s=a.h(0,"kind"),r=J.A(s==null?"session":s),q=A.nK(A.aI(a.h(0,"last_used_at"))),p=J.k(a.h(0,"current"),!0)?" \xb7 this device":"",o=q.length===0?"never used":"active "+q
return r+" "+o+p},
oh:function oh(a,b){this.a=a
this.b=b},
oe:function oe(){},
of:function of(){},
og:function og(){},
mA:function mA(a,b){this.a=a
this.b=b},
y_(a,b){var s,r,q,p,o,n,m,l="site_status",k=A.bN("Your sites","member-site"),j=k.querySelector(".trellis-member-card-body")
if(j==null)j=A.ab(j)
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
m===$&&A.I()
m.f.l(0,l,new A.oo(new A.bb(A.xM(),r,A.j(s,o),A.j(s,s)),new A.bb(A.xL(),q,A.j(s,o),A.j(s,s)),p))
return k},
wP(a){var s,r,q,p=v.G,o=p.document.createElement("div")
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
wK(a){var s,r=v.G,q=r.document.createElement("div")
q.className="trellis-member-row-item"
s=r.document.createElement("span")
s.className="trellis-member-row-value"
s.textContent=A.rk(a)
q.appendChild(s)
return q},
rk(a){var s,r,q=a.h(0,"domain")
if(q==null)q=a.h(0,"name")
s=J.A(q==null?"request":q)
q=a.h(0,"status")
r=J.A(q==null?"":q)
return r.length===0?s:s+" \u2014 "+r},
oo:function oo(a,b,c){this.a=a
this.b=b
this.c=c},
oi:function oi(){},
oj:function oj(){},
ok:function ok(){},
ol:function ol(){},
om:function om(){},
on:function on(){},
y0(a,b){var s,r,q,p="village_standing",o={},n=A.bN("Village","member-village"),m=n.querySelector(".trellis-member-card-body")
if(m==null)m=A.ab(m)
s=v.G.document.createElement("p")
s.className="trellis-member-empty"
s.textContent="Loading\u2026"
m.appendChild(s)
o.a=null
r=$.aC()
m.appendChild(A.bL(p))
q=r.a
q===$&&A.I()
q.f.l(0,p,new A.op(o,m,s))
return n},
op:function op(a,b,c){this.a=a
this.b=b
this.c=c},
va(a){var s,r,q,p=null
if(!t.f.b(a))return p
s=a.h(0,"html")
if(typeof s!="string"||s.length===0)return p
r=a.h(0,"v")
r=r==null?p:J.A(r)
if(r==null)r=""
q=a.h(0,"source")
q=q==null?p:J.A(q)
return new A.e2(r,s,q==null?"cache":q)},
qi(){var s=new A.kT()
s.a=$.d8().bs(t.J)
return s},
ql(a,b){var s,r,q=null,p=$.kV.h(0,a)
if(p==null)p=A.qk(a)
s=p==null?q:new A.aS(p.b)
r=s==null?q:s.a
if(r==null||r.length===0)return q
return new A.hr(r).bo(new A.bo(b,q))},
uY(a){var s,r=$.kV.h(0,a)
if(r!=null)return r
s=A.qk(a)
if(s!=null)$.kV.l(0,a,s)
return s},
qk(a){var s,r,q
try{s=v.G.window.localStorage.getItem("trellis_tpl_"+a)
if(s==null)return null
r=A.va(B.e.X(s,null))
return r}catch(q){return null}},
oQ(a,b,c,d){var s,r=new A.e2(b,c,d)
$.kV.l(0,a,r)
try{v.G.window.localStorage.setItem("trellis_tpl_"+a,B.e.aq(r.dd(),null))}catch(s){}},
aS:function aS(a){this.a=a},
e2:function e2(a,b,c){this.a=a
this.b=b
this.c=c},
kT:function kT(){this.a=$},
kU:function kU(a,b,c){this.a=a
this.b=b
this.c=c},
ar(a,b,c,d){var s=A.x_(new A.lC(c),t.m)
s=s==null?null:A.aJ(s)
if(s!=null)a.addEventListener(b,s,!1)
return new A.eb(a,b,s,!1)},
x_(a,b){var s=$.x
if(s===B.h)return a
return s.eK(a,b)},
oA:function oA(a,b){this.a=a
this.$ti=b},
eb:function eb(a,b,c,d){var _=this
_.b=a
_.c=b
_.d=c
_.e=d},
lC:function lC(a){this.a=a},
nA(){var s=0,r=A.t(t.H)
var $async$nA=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:s=2
return A.i(A.ne(new A.nB(),new A.nC()),$async$nA)
case 2:return A.q(null,r)}})
return A.r($async$nA,r)},
nC:function nC(){},
nB:function nB(){},
xQ(a){if(typeof dartPrint=="function"){dartPrint(a)
return}if(typeof console=="object"&&typeof console.log!="undefined"){console.log(a)
return}if(typeof print=="function"){print(a)
return}throw"Unable to print message: "+String(a)},
uk(a,b,c,d,e,f){var s=a[b]()
return s},
qo(a){var s=$.B
return new A.kC(s==null?$.B=new A.S(A.c([],t.P)):s,a)},
rG(a){var s,r=B.a.a3(a),q=A.y3(r," ","T",0)
if(!B.a.jZ(q,"Z")){r=A.fR("[+-]\\d{2}:?\\d{2}$",!1)
s=r.b.test(q)}else s=!0
return A.oy(!s?q+"Z":q).df()}},B={}
var w=[A,J,B]
var $={}
A.eS.prototype={
sjI(a){var s,r=this
if(J.k(a,r.c))return
if(a==null){r.cl()
r.c=null
return}s=r.a.$0()
if(a.f7(s)){r.cl()
r.c=a
return}if(r.b==null)r.b=A.aT(a.aG(s),r.gcL())
else if(r.c.f6(a)){r.cl()
r.b=A.aT(a.aG(s),r.gcL())}r.c=a},
cl(){var s=this.b
if(s!=null)s.a2()
this.b=null},
j9(){var s=this,r=s.a.$0(),q=s.c
q.toString
if(!r.f7(q)){s.b=null
q=s.d
if(q!=null)q.$0()}else s.b=A.aT(q.aG(r),s.gcL())}}
A.i0.prototype={
aU(){var s=0,r=A.t(t.H),q=this
var $async$aU=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:s=2
return A.i(q.a.$0(),$async$aU)
case 2:s=3
return A.i(q.b.$0(),$async$aU)
case 3:return A.q(null,r)}})
return A.r($async$aU,r)},
kB(){return A.uc(new A.i4(this),new A.i5(this))},
iI(){return A.ua(new A.i1(this))},
ed(){return A.ub(new A.i2(this),new A.i3(this))}}
A.i4.prototype={
$0(){var s=0,r=A.t(t.m),q,p=this,o
var $async$$0=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:o=p.a
s=3
return A.i(o.aU(),$async$$0)
case 3:q=o.ed()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$$0,r)},
$S:69}
A.i5.prototype={
$1(a){return this.fC(a)},
$0(){return this.$1(null)},
fC(a){var s=0,r=A.t(t.m),q,p=this,o
var $async$$1=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:o=p.a
s=3
return A.i(o.a.$1(a),$async$$1)
case 3:q=o.iI()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$$1,r)},
$S:29}
A.i1.prototype={
$1(a){return this.fB(a)},
$0(){return this.$1(null)},
fB(a){var s=0,r=A.t(t.m),q,p=this,o
var $async$$1=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:o=p.a
s=3
return A.i(o.b.$0(),$async$$1)
case 3:q=o.ed()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$$1,r)},
$S:29}
A.i2.prototype={
$1(a){var s,r,q,p=$.ac().ga0(),o=p.a,n=a.hostElement
n.toString
s=a.viewConstraints
r=$.rf
$.rf=r+1
q=new A.hc(r,o,A.pT(n),A.pQ(n))
q.dw(r,o,n,s)
p.fl(q,a)
return r},
$S:43}
A.i3.prototype={
$1(a){return $.ac().ga0().eX(a)},
$S:14}
A.i7.prototype={}
A.mF.prototype={
$1(a){var s=A.aK().b
s=s==null?null:s.canvasKitBaseUrl
return(s==null?"https://www.gstatic.com/flutter-canvaskit/c416acfeb8126e097f758c664aaa3da929e27da0/":s)+a},
$S:38}
A.kJ.prototype={
iQ(){var s,r,q,p,o,n,m=this,l=m.r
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
l.K(0)
for(s=m.d,r=s.length,q=v.G,p=0;p<s.length;s.length===r||(0,A.M)(s),++p){o=s[p]
n=o.a
m.r.registerFont(o.b,n)
J.eR(l.aw(n,new A.kK()),new q.window.flutterCanvasKit.Font(o.c))}for(s=m.e,p=0;!1;++p){o=s[p]
r=o.a
m.r.registerFont(o.b,r)
J.eR(l.aw(r,new A.kL()),new q.window.flutterCanvasKit.Font(o.c))}},
ah(a){return this.kn(a)},
kn(a9){var s=0,r=A.t(t.x),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8
var $async$ah=A.u(function(b0,b1){if(b0===1)return A.p(b1,r)
for(;;)switch(s){case 0:a7=A.c([],t.gp)
for(o=a9.a,n=o.length,m=!1,l=0;l<o.length;o.length===n||(0,A.M)(o),++l){k=o[l]
j=k.a
if(j==="Roboto")m=!0
for(i=k.b,h=i.length,g=0;g<i.length;i.length===h||(0,A.M)(i),++g){f=i[g]
e=$.hH
d=f.a
a7.push(p.aM(d,e.ce(d),j))}}if(!m)a7.push(p.aM("Roboto",$.ts(),"Roboto"))
c=A.j(t.N,t._)
b=A.c([],t.do)
a8=J
s=3
return A.i(A.jt(a7,t.Y),$async$ah)
case 3:o=a8.ai(b1)
case 4:if(!o.m()){s=5
break}n=o.gn()
j=n.b
i=n.a
if(j!=null)b.push(new A.bq(i,j))
else{n=n.c
n.toString
c.l(0,i,n)}s=4
break
case 5:o=$.eQ().aZ()
s=6
return A.i(o,$async$ah)
case 6:a=A.c([],t.s)
for(o=b.length,n=t.k,j=$.am.a,i=p.d,h=v.G,e=t.t,l=0;l<b.length;b.length===o||(0,A.M)(b),++l){d=b[l]
a0=d.a
a1=null
a2=d.b
a1=a2
a3=J.ot(a1.a)
d=$.am.b
if(d===$.am)A.ao(A.oF(j))
d=d.Typeface.MakeFreeTypeFaceFromData(n.a(B.k.gaD(a3)))
a4=a1.c
if(d!=null){a.push(a0)
a5=new h.window.flutterCanvasKit.Font(d)
a6=A.kk(A.c([0],e))
a5.getGlyphBounds(a6,null,null)
i.push(new A.cc(a4,a3,d))}else{d=$.aX()
a6=a1.b
d.$1("Failed to load font "+a4+" at "+a6)
$.aX().$1("Verify that "+a6+" contains a valid font.")
c.l(0,a0,new A.dn())}}p.kL()
q=new A.da()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$ah,r)},
kL(){var s,r,q,p,o,n,m=new A.kM()
for(s=this.c,r=s.length,q=this.d,p=0;p<s.length;s.length===r||(0,A.M)(s),++p){o=s[p]
n=m.$3(o.a,o.b,o.c)
if(n!=null)q.push(n)}B.c.K(s)
this.iQ()},
aM(a,b,c){return this.hK(a,b,c)},
hK(a,b,c){var s=0,r=A.t(t.Y),q,p=2,o=[],n=this,m,l,k,j,i
var $async$aM=A.u(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:j=null
p=4
s=7
return A.i(A.hN(b),$async$aM)
case 7:m=e
if(!m.gd1()){$.aX().$1("Font family "+c+" not found (404) at "+b)
q=new A.c_(a,null,new A.fj())
s=1
break}s=8
return A.i(A.u4(m.gff().a),$async$aM)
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
K(a){}}
A.kK.prototype={
$0(){return A.c([],t.O)},
$S:25}
A.kL.prototype={
$0(){return A.c([],t.O)},
$S:25}
A.kM.prototype={
$3(a,b,c){var s=J.ot(a),r=$.am.a9().Typeface.MakeFreeTypeFaceFromData(t.k.a(B.k.gaD(s)))
if(r!=null)return A.uP(s,c,r)
else{$.aX().$1("Failed to load font "+c+" at "+b)
$.aX().$1("Verify that "+b+" contains a valid font.")
return null}},
$S:44}
A.cc.prototype={}
A.dW.prototype={}
A.c_.prototype={}
A.iE.prototype={}
A.iu.prototype={
ghY(){var s,r,q,p=this.f
if(p===$){if(A.aK().geL()===B.V)s=new A.lg()
else{r=t.N
q=t.ew
s=new A.kJ(A.dz(r),A.c([],t.d6),A.c([],q),A.c([],q),A.j(r,t.l))}this.f!==$&&A.Y()
p=this.f=s}return p},
aZ(){var s=0,r=A.t(t.H),q,p=this,o
var $async$aZ=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:o=p.e
q=o==null?p.e=new A.ix(p).$0():o
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$aZ,r)}}
A.iv.prototype={
$1(a){var s=new A.ct(A.ad(v.G.document,"flt-canvas-container"),a,new A.aA(new A.C($.x,t.D),t.h))
s.dv(a)
return s},
$S:59}
A.iw.prototype={
$1(a){var s=new A.cs(a,new A.aA(new A.C($.x,t.D),t.h))
s.dv(a)
return s},
$S:71}
A.ix.prototype={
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
return A.i(A.d6(o,t.m),$async$$0)
case 8:n.b=b
s=6
break
case 7:n=$.am
s=9
return A.i(A.hL(),$async$$0)
case 9:n.b=b
o.window.flutterCanvasKit=$.am.a9()
case 6:case 3:o=q.a
p=A.tN()
o.a=p
p.eT()
$.tM.b=o
o=A.vc(o.h0(),t.H)
s=10
return A.i(o,$async$$0)
case 10:return A.q(null,r)}})
return A.r($async$$0,r)},
$S:15}
A.f_.prototype={
dv(a){var s=this
s.r=s.a.eD(B.O,s.gfb())
s.cC()
s.cA()},
gdu(){var s=A.aK().b
s=s==null?null:s.canvasKitForceCpuOnly
if(s==null?!1:s){this.d="canvasKitForceCpuOnly is set to true"
return!1}s=$.mD
if((s==null?$.mD=A.r1():s)===-1){this.d="webGLVersion is -1"
return!1}if(this.e)return!1
return!0},
gi9(){$===$&&A.I()
return $},
cA(){var s=0,r=A.t(t.H),q=this
var $async$cA=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:q.dQ()
q.w.bS()
return A.q(null,r)}})
return A.r($async$cA,r)},
kt(){var s=this
s.gi9().bS()
s.d9(s.a.eD(B.O,s.gfb()))},
iP(){var s,r,q,p,o=this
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
hF(){var s=this,r=$.mD
if(r==null)r=$.mD=A.r1()
s.f=s.dZ({antialias:0,majorVersion:r})
r=$.am.a9().MakeGrContext(s.f)
s.y=r
if(r==null){s.e=!0
s.d="failed to create GrContext."}},
dQ(){if(this.gdu())this.hF()
this.iP()},
ef(){var s,r=this
if(!$.pL){$.pL=!0
$.aX().$1("WARNING: Falling back to CPU-only rendering. Reason: "+A.d(r.d))}s=r.c
if(s!=null)s.dispose()
r.c=r.dR()},
d9(a){return this.kJ(a)},
kJ(a){var s=0,r=A.t(t.H),q=this,p
var $async$d9=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:p=q.c
if(p!=null)p.dispose()
q.y=q.c=null
q.r=a
q.cC()
q.dQ()
return A.q(null,r)}})
return A.r($async$d9,r)}}
A.cs.prototype={
dZ(a){var s=$.am.a9(),r=this.r
r===$&&A.I()
return J.a3(s.GetWebGLContext(r,a))},
dR(){var s=$.am.a9(),r=this.r
r===$&&A.I()
return s.MakeSWCanvasSurface(r)},
cC(){},
$ioJ:1}
A.ct.prototype={
dZ(a){var s=$.am.a9(),r=this.r
r===$&&A.I()
return J.a3(s.GetWebGLContext(r,a))},
dR(){var s=$.am.a9(),r=this.r
r===$&&A.I()
return s.MakeSWCanvasSurface(r)},
cC(){var s=this.r
s===$&&A.I()
this.Q.appendChild(s)},
$ioK:1}
A.dd.prototype={
eD(a,b){var s=this.dP(a),r=A.ah(new A.iy(this,b,s))
this.a.l(0,s,r)
s.addEventListener("webglcontextlost",r)
return s}}
A.iy.prototype={
$1(a){var s,r,q
this.b.$0()
s=this.a
r=this.c
q=s.a.C(0,r)
if(q!=null)r.removeEventListener("webglcontextlost",q)
s.eW(r)},
$S:1}
A.c8.prototype={
dP(a){return new v.G.OffscreenCanvas(a.a,a.b)},
eW(a){}}
A.ca.prototype={
dP(a){var s,r,q,p=A.rw(null,null),o=a.a
p.width=o
s=a.b
p.height=s
r=$.aN().gW()
q=p.style
A.w(q,"width",A.d(o/r)+"px")
A.w(q,"height",A.d(s/r)+"px")
A.w(q,"position","absolute")
return p},
eW(a){a.remove()}}
A.f3.prototype={
j(a){return A.fr(this.a,"[","]")}}
A.f7.prototype={}
A.kf.prototype={
cX(a){return this.b.aw(a,new A.kg(this,a))},
eT(){return this.a.eU()}}
A.kg.prototype={
$0(){var s=this.b,r=A.ad(v.G.document,"flt-scene")
s.gZ().dq(r)
return new A.c7(s,new A.fS(),new A.f4(),r)},
$S:45}
A.c7.prototype={}
A.kl.prototype={
cX(a){return this.c.aw(a,new A.km(this,a))},
eT(){return this.a.eU()}}
A.km.prototype={
$0(){return A.uE(this.b,this.a)},
$S:63}
A.c9.prototype={}
A.ku.prototype={}
A.cQ.prototype={}
A.fS.prototype={}
A.dV.prototype={
eU(){var s=this.b.$1(this.a)
this.c.push(s)
return s}}
A.fH.prototype={}
A.fJ.prototype={}
A.kQ.prototype={}
A.bQ.prototype={
S(){return"CanvasKitVariant."+this.b}}
A.jp.prototype={
geL(){var s=this.b,r=s==null?null:s.canvasKitVariant
return A.u7(B.bl,r==null?"auto":r)},
gfa(){var s=this.b
return s==null?null:s.nonce}}
A.ff.prototype={
gjQ(){var s,r=v.G,q=r.window,p=q.devicePixelRatio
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
A.iY.prototype={
$1(a){return this.a.warn(a)},
$S:65}
A.j0.prototype={
$1(a){a.toString
return A.aH(a)},
$S:66}
A.nJ.prototype={
$1(a){a.toString
return A.ab(a)},
$S:16}
A.fn.prototype={
gfW(){return this.b.status},
gd1(){var s=this.b,r=s.status>=200&&s.status<300,q=s.status,p=s.status,o=s.status>307&&s.status<400
return r||q===0||p===304||o},
gff(){var s=this
if(!s.gd1())throw A.a(new A.jy(s.a,s.gfW()))
return new A.jz(s.b)},
$ipV:1}
A.jz.prototype={
c5(a){var s=0,r=A.t(t.H),q=this,p,o,n,m
var $async$c5=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:m=q.a.body.getReader()
p=t.bm
case 2:s=4
return A.i(A.vb(m),$async$c5)
case 4:o=c
if(o.done){s=3
break}n=o.value
n.toString
a.$1(p.a(n))
s=2
break
case 3:return A.q(null,r)}})
return A.r($async$c5,r)}}
A.jy.prototype={
j(a){return'Flutter Web engine failed to fetch "'+this.a+'". HTTP request succeeded, but the server responded with HTTP status '+this.b+"."}}
A.jx.prototype={
j(a){return'Flutter Web engine failed to complete HTTP request to fetch "'+this.a+'": '+A.d(this.b)}}
A.j1.prototype={
$1(a){a.toString
return t.k.a(a)},
$S:88}
A.lA.prototype={
$1(a){a.toString
return A.ab(a)},
$S:16}
A.iZ.prototype={
$1(a){a.toString
return A.ab(a)},
$S:16}
A.f9.prototype={}
A.dh.prototype={}
A.nh.prototype={
$2(a,b){this.a.$2(B.c.eM(a,t.m),b)},
$S:83}
A.nb.prototype={
$1(a){var s=A.oS(a)
if(B.bO.t(0,B.c.gd5(s.gfe())))return s.j(0)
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
A.nk.prototype={
$1(a){if(a.length!==1)throw A.a(A.bP(u.g))
this.a.a=B.c.gT(a)},
$S:96}
A.nl.prototype={
$1(a){return this.a.v(0,a)},
$S:97}
A.nm.prototype={
$1(a){var s,r
t.a.a(a)
s=A.aH(a.h(0,"family"))
r=J.ov(t.j.a(a.h(0,"fonts")),new A.nj(),t.c2)
r=A.aP(r,r.$ti.i("a4.E"))
return new A.c0(s,r)},
$S:103}
A.nj.prototype={
$1(a){var s,r,q,p=t.N,o=A.j(p,p)
for(p=t.a.a(a).gaf(),p=p.gq(p),s=null;p.m();){r=p.gn()
q=r.a
r=r.b
if(q==="asset"){A.aH(r)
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
A.nw.prototype={
$2(a,b){var s,r
for(s=$.bK.length,r=0;r<$.bK.length;$.bK.length===s||(0,A.M)($.bK),++r)$.bK[r].$0()
return A.oB(new A.bA(),t.cJ)},
$S:51}
A.nx.prototype={
$0(){var s=0,r=A.t(t.H),q
var $async$$0=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:q=$.eQ().aZ()
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$$0,r)},
$S:18}
A.jo.prototype={
$1(a){return this.a.$1(a)},
$S:14}
A.jq.prototype={
$1(a){return A.ox(this.a.$1(a))},
$0(){return this.$1(null)},
$S:26}
A.jr.prototype={
$0(){return A.ox(this.a.$0())},
$S:42}
A.jn.prototype={
$1(a){return A.ox(this.a.$1(a))},
$0(){return this.$1(null)},
$S:26}
A.iO.prototype={
$2(a,b){this.a.bp(new A.iM(a),new A.iN(b),t.b)},
$S:52}
A.iM.prototype={
$1(a){var s=this.a
s.call(s,a)},
$S:41}
A.iN.prototype={
$2(a,b){var s,r,q,p=v.G.Error
p.toString
t.L.a(p)
s=A.d(a)+"\n"
r=b.j(0)
if(!B.a.E(r,"\n"))s+="\nDart stack trace:\n"+r
q=this.a
q.call(q,A.x7(p,[s]))},
$S:27}
A.n_.prototype={
$1(a){return a.a.altKey},
$S:6}
A.n0.prototype={
$1(a){return a.a.altKey},
$S:6}
A.n1.prototype={
$1(a){return a.a.ctrlKey},
$S:6}
A.n2.prototype={
$1(a){return a.a.ctrlKey},
$S:6}
A.n3.prototype={
$1(a){return a.gbu()},
$S:6}
A.n4.prototype={
$1(a){return a.gbu()},
$S:6}
A.n5.prototype={
$1(a){return a.a.metaKey},
$S:6}
A.n6.prototype={
$1(a){return a.a.metaKey},
$S:6}
A.mE.prototype={
$0(){var s=this.a,r=s.a
return r==null?s.a=this.b.$0():r},
$S(){return this.c.i("0()")}}
A.fx.prototype={
h9(){var s=this
s.dA("keydown",new A.jN(s))
s.dA("keyup",new A.jO(s))},
gcs(){var s,r,q,p=this,o=p.a
if(o===$){s=$.N().ga_()
r=t.S
q=s===B.q||s===B.o
s=A.up(s)
p.a!==$&&A.Y()
o=p.a=new A.jR(p.giu(),q,s,A.j(r,r),A.j(r,t.ge))}return o},
dA(a,b){var s=A.aJ(new A.jP(b))
this.b.l(0,a,s)
v.G.window.addEventListener(a,s,!0)},
iv(a){var s={}
s.a=null
$.ac().kj(a,new A.jQ(s))
s=s.a
s.toString
return s}}
A.jN.prototype={
$1(a){var s
this.a.gcs().f0(new A.aZ(a))
s=$.fP
if(s!=null)s.f1(a)},
$S:1}
A.jO.prototype={
$1(a){var s
this.a.gcs().f0(new A.aZ(a))
s=$.fP
if(s!=null)s.f1(a)},
$S:1}
A.jP.prototype={
$1(a){var s=$.Z
if((s==null?$.Z=A.aY():s).d8(a))this.a.$1(a)},
$S:1}
A.jQ.prototype={
$1(a){this.a.a=!1},
$S:12}
A.aZ.prototype={
gbu(){var s=this.a.shiftKey
return s==null?!1:s}}
A.jR.prototype={
ek(a,b,c){var s,r={}
r.a=!1
s=t.H
A.ue(a,s).ai(new A.jX(r,this,c,b),s)
return new A.jY(r)},
j3(a,b,c){var s,r,q,p=this
if(!(p.b&&B.c.cR($.tc(),p.f.geR())))return
s=p.ek(B.Y,new A.jZ(c,a,b),new A.k_(p,a))
r=p.r
q=r.C(0,a)
if(q!=null)q.$0()
r.l(0,a,s)},
i2(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e=a.a,d=e.timeStamp
d.toString
s=A.p2(d)
d=e.key
d.toString
r=e.code
r.toString
q=A.uo(r)
p=!(d.length>1&&d.charCodeAt(0)<127&&d.charCodeAt(1)<127)
o=A.w1(new A.jT(g,d,a,p,q),t.S)
if(e.type!=="keydown")if(g.b){r=e.code
r.toString
r=r==="CapsLock"
n=r}else n=!1
else n=!0
if(g.b){r=e.code
r.toString
r=r==="CapsLock"}else r=!1
if(r){g.ek(B.y,new A.jU(s,q,o),new A.jV(g,q))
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
$.tf().I(0,new A.jW(g,o,a,s))
if(p)if(!l)g.j3(q,o.$0(),s)
else{r=g.r.C(0,q)
if(r!=null)r.$0()}if(p)h=d
else h=f
d=j==null?o.$0():j
r=m===B.j?f:h
if(g.d.$1(new A.aq(m,q,d,r,!1)))e.preventDefault()},
f0(a){var s=this,r={},q=a.a
if(q.key==null||q.code==null)return
r.a=!1
s.d=new A.k0(r,s)
try{s.i2(a)}finally{if(!r.a)s.d.$1(B.aL)
s.d=null}},
bM(a,b,c,d,e){var s,r=this,q=r.f,p=q.A(a),o=q.A(b),n=p||o,m=d===B.m&&!n,l=d===B.j&&n
if(m){A.p2(e)
r.a.$1(new A.aq(B.m,a,c,null,!0))
q.l(0,a,c)}if(l&&p){s=q.h(0,a)
s.toString
r.ep(e,a,s)}if(l&&o){q=q.h(0,b)
q.toString
r.ep(e,b,q)}},
ep(a,b,c){A.p2(a)
this.a.$1(new A.aq(B.j,b,c,null,!0))
this.f.C(0,b)}}
A.jX.prototype={
$1(a){var s=this,r=s.a.a
if(!r){s.c.$0()
s.b.a.$1(s.d.$0())}},
$S:61}
A.jY.prototype={
$0(){this.a.a=!0},
$S:0}
A.jZ.prototype={
$0(){return new A.aq(B.j,this.b,this.c,null,!0)},
$S:32}
A.k_.prototype={
$0(){this.a.f.C(0,this.b)},
$S:0}
A.jT.prototype={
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
A.jU.prototype={
$0(){return new A.aq(B.j,this.b,this.c.$0(),null,!0)},
$S:32}
A.jV.prototype={
$0(){this.a.f.C(0,this.b)},
$S:0}
A.jW.prototype={
$2(a,b){var s,r,q=this
if(J.k(q.b.$0(),a))return
s=q.a
r=s.f
if(r.jy(a)&&!b.$1(q.c))r.a6(0,new A.jS(s,a,q.d))},
$S:73}
A.jS.prototype={
$2(a,b){var s=this.b
if(b!==s)return!1
this.a.d.$1(new A.aq(B.j,a,s,null,!0))
return!0},
$S:82}
A.k0.prototype={
$1(a){this.a.a=!0
return this.b.a.$1(a)},
$S:28}
A.f4.prototype={}
A.fg.prototype={
h6(){var s,r,q,p,o,n,m=this,l=$.py()
l.cP("(prefers-color-scheme: dark)",m.gjf())
l.cP("(prefers-reduced-motion: reduce)",m.gjh())
l.cP("(forced-colors: active)",m.gja())
m.hm()
m.hk()
$.bK.push(m.gbV())
l=m.gdC()
s=m.gel()
r=l.b
if(r.length===0){q=v.G
q.window.addEventListener("focus",l.gdV())
q.window.addEventListener("blur",l.gdD())
q.document.addEventListener("visibilitychange",l.gey())
q=l.d
p=l.c
o=p.d
n=l.giA()
q.push(new A.P(o,A.o(o).i("P<1>")).a5(n))
p=p.e
q.push(new A.P(p,A.o(p).i("P<1>")).a5(n))}r.push(s)
s.$1(l.a)
l=m.gcO()
s=v.G
r=s.document.body
if(r!=null)r.addEventListener("keydown",l.ge2())
r=s.document.body
if(r!=null)r.addEventListener("keyup",l.ge3())
r=l.a.d
l.e=new A.P(r,A.o(r).i("P<1>")).a5(l.gi6())
s=s.document.body
if(s!=null){l=$.Z
s.prepend((l==null?$.Z=A.aY():l).d.a.geC())}l=m.ga0().e
m.a=new A.P(l,A.o(l).i("P<1>")).a5(new A.jd(m))
m.hl()},
O(){var s=this,r=$.py(),q=r.a,p=A.o(q).i("U<1>"),o=A.aP(new A.U(q,p),p.i("f.E"))
B.c.I(o,r.ghf())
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
B.c.C(q,s.gel())
if(q.length===0)r.jJ()
r=s.gcO()
q=v.G
p=q.document.body
if(p!=null)p.removeEventListener("keydown",r.ge2())
q=q.document.body
if(q!=null)q.removeEventListener("keyup",r.ge3())
r=r.e
if(r!=null)r.a2()
r=$.Z;(r==null?$.Z=A.aY():r).d.a.geC().remove()
r=s.a
r===$&&A.I()
r.a2()
r=s.ga0()
q=r.b
p=A.o(q).i("U<1>")
q=A.aP(new A.U(q,p),p.i("f.E"))
B.c.I(q,r.gjS())
r.d.D()
r.e.D()},
ga0(){var s,r=this.r
if(r===$){s=t.S
r=this.r=new A.fi(this,A.j(s,t.R),A.j(s,t.m),A.cN(!0,s),A.cN(!0,s))}return r},
gdC(){var s,r,q,p=this,o=p.w
if(o===$){s=p.ga0()
r=A.c([],t.au)
q=A.c([],t.bx)
p.w!==$&&A.Y()
o=p.w=new A.h8(s,r,B.v,q)}return o},
d4(){},
gcO(){var s,r=this,q=r.z
if(q===$){s=r.ga0()
r.z!==$&&A.Y()
q=r.z=new A.h0(s,r.gkk(),B.ad)}return q},
kl(a){A.eM(null,null,a)},
kj(a,b){b.$1(!1)},
c0(a,b,c){var s
if(a==="dev.flutter/channel-buffers")try{s=$.pv()
b.toString
s.kd(b)}finally{c.$1(null)}else $.pv().kE(a,b,c)},
hk(){var s=this
if(s.k1!=null)return
s.c=s.c.eS(A.oz())
s.k1=A.pS(v.G.window,"languagechange",A.ah(new A.j9(s)))},
jj(a){var s=this.c
if(s.e!==a){this.c=s.js(a)
return!0}return!1},
jd(a){var s=this.c
if(s.x!=a){this.c=s.jq(a)
return!0}return!1},
jc(a){var s=this.c
if(s.y!=a){this.c=s.jp(a)
return!0}return!1},
jk(a){var s=this.c
if(s.z!=a){this.c=s.jt(a)
return!0}return!1},
je(a){var s=this.c
if(s.Q!=a){this.c=s.jr(a)
return!0}return!1},
hm(){var s,r,q=this,p="9999px",o=v.G,n=A.ad(o.document,"p")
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
o=A.rx(new A.jb(q,9999/(r==null?16:r)))
q.k4=o
n=q.ok
n.toString
o.observe(n)},
iZ(a){this.c0("flutter/lifecycle",J.pB(B.k.gaD(B.C.aW(a.S()))),new A.jc())},
jg(a){var s=null,r=a?B.aj:B.P,q=this.c
if(q.d!==r){this.c=q.jE(r)
A.bt(s,s)
A.bt(s,s)}},
jb(a){var s,r,q=null
$.pU=a
s=this.c
r=s.a
if((r.a&32)!==0!==a){this.c=s.cV(r.jD(a))
A.bt(q,q)
A.bt(q,q)}},
ji(a){var s=null,r=this.c,q=r.a
if((q.a&16)!==0!==a){this.c=r.cV(q.jG(a,a))
A.bt(s,s)
A.bt(s,s)}},
hl(){var s=A.ah(new A.ja(this))
v.G.document.addEventListener("click",s,!0)},
hX(a){var s,r,q=a.target
while(q!=null){s=A.c1(q,"Element")
if(s){r=q.getAttribute("id")
if(r!=null&&B.a.E(r,"flt-semantic-node-"))if(this.e5(q))if(A.fO(B.a.R(r,18),null)!=null)return new A.kh(q)}q=q.parentNode}return null},
hW(a){var s,r=a.tabIndex
if(r!=null&&r>=0)return a
this.eo(a)
s=a.querySelector('[tabindex]:not([tabindex="-1"])')
if(s!=null)return s
return this.hV(a)},
eo(a){var s,r,q,p=a.getAttribute("id")
if(p==null||!B.a.E(p,"flt-semantic-node-"))return!1
s=A.fO(B.a.R(p,18),null)
if(s==null)return!1
r=t.c3.a($.ac().ga0().b.h(0,0))
q=r==null?null:r.gdm().e
if(q==null)return!1
q.h(0,s)
return!1},
hV(a){var s,r,q=a.querySelectorAll('[id^="flt-semantic-node-"]')
for(s=new A.cf(q,t.cl);s.m();){r=A.ab(q.item(s.b))
this.eo(r)}return null},
ie(a){var s,r,q=A.c1(a,"MouseEvent")
if(!q)return!1
s=a.clientX
r=a.clientY
if(s<=2&&r<=2&&s>=0&&r>=0)return!0
if(this.ic(a,s,r))return!0
return!1},
ic(a,b,c){var s
if(b!==B.d.fo(b)||c!==B.d.fo(c))return!1
s=a.target
if(s==null)return!1
return this.e5(s)},
e5(a){var s=a.getAttribute("role"),r=a.tagName.toLowerCase()
return r==="button"||s==="button"||r==="a"||s==="link"||s==="tab"}}
A.jd.prototype={
$1(a){this.a.d4()},
$S:7}
A.j9.prototype={
$1(a){var s=this.a
s.c=s.c.eS(A.oz())
A.bt(null,null)},
$S:1}
A.jb.prototype={
$2(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e=A.rA(),d=this.a,c=d.ok
c.toString
s=v.G
r=A.hO(A.di(s.window,c).getPropertyValue("line-height"))
if(r==null)r=f
c=d.ok
c.toString
q=A.ph(c)
if(q==null)q=f
p=q!=null&&r!=null&&r!==9999?r/q:f
c=d.ok
c.toString
o=A.hO(A.di(s.window,c).getPropertyValue("word-spacing"))
if(o==null)o=f
c=d.ok
c.toString
n=A.hO(A.di(s.window,c).getPropertyValue("letter-spacing"))
if(n==null)n=f
c=d.ok
c.toString
m=A.hO(A.di(s.window,c).getPropertyValue("margin-bottom"))
if(m==null)m=f
l=d.jj(e)
k=d.jd(p===this.b?f:p)
j=d.jc(n===9999?f:n)
i=d.jk(o===9999?f:o)
h=d.je(m===9999?f:m)
g=k||j||i||h
if(!l&&!g)return
A.bt(f,f)
if(l)A.bt(f,f)
if(g)d.d4()},
$S:30}
A.jc.prototype={
$1(a){},
$S:13}
A.ja.prototype={
$1(a){var s,r,q,p,o=this.a
if(!o.ie(a))return
s=o.hX(a)
if(s!=null){r=s.a
q=v.G.document.activeElement
if(q!=null)r=q===r||r.contains(q)
else r=!1
r=!r}else r=!1
if(r){p=o.hW(s.a)
if(p!=null)p.focus($.pj())}},
$S:1}
A.dM.prototype={
bf(a,b,c,d,e){var s=this,r=d==null?s.e:d,q=J.k(b,B.f)?s.x:A.hF(b),p=J.k(a,B.f)?s.y:A.hF(a),o=J.k(e,B.f)?s.z:A.hF(e),n=J.k(c,B.f)?s.Q:A.hF(c)
return new A.dM(s.a,!1,s.c,s.d,r,s.f,s.r,s.w,q,p,o,n)},
jr(a){return this.bf(B.f,B.f,a,null,B.f)},
jt(a){return this.bf(B.f,B.f,B.f,null,a)},
jp(a){return this.bf(a,B.f,B.f,null,B.f)},
jq(a){return this.bf(B.f,a,B.f,null,B.f)},
js(a){return this.bf(B.f,B.f,B.f,a,B.f)},
bT(a,b,c,d){var s=this,r=a==null?s.a:a,q=d==null?s.c:d,p=c==null?s.d:c,o=b==null?s.f:b
return new A.dM(r,!1,q,p,s.e,o,s.r,s.w,s.x,s.y,s.z,s.Q)},
cV(a){return this.bT(a,null,null,null)},
jE(a){return this.bT(null,null,a,null)},
jF(a){return this.bT(null,null,null,a)},
eS(a){return this.bT(null,a,null,null)}}
A.kh.prototype={}
A.i6.prototype={
b_(a){var s,r,q
if(a!==this.a){this.a=a
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.M)(s),++q)s[q].$1(a)}}}
A.h8.prototype={
jJ(){var s,r,q=this,p=v.G
p.window.removeEventListener("focus",q.gdV())
p.window.removeEventListener("blur",q.gdD())
p.document.removeEventListener("visibilitychange",q.gey())
for(p=q.d,s=p.length,r=0;r<p.length;p.length===s||(0,A.M)(p),++r)p[r].a2()
B.c.K(p)},
gdV(){var s,r=this,q=r.e
if(q===$){s=A.ah(new A.ls(r))
r.e!==$&&A.Y()
r.e=s
q=s}return q},
gdD(){var s,r=this,q=r.f
if(q===$){s=A.ah(new A.lr(r))
r.f!==$&&A.Y()
r.f=s
q=s}return q},
gey(){var s,r=this,q=r.r
if(q===$){s=A.ah(new A.lt(r))
r.r!==$&&A.Y()
r.r=s
q=s}return q},
iB(a){if(this.c.b.a===0)this.b_(B.af)
else this.b_(B.v)}}
A.ls.prototype={
$1(a){this.a.b_(B.v)},
$S:1}
A.lr.prototype={
$1(a){this.a.b_(B.ag)},
$S:1}
A.lt.prototype={
$1(a){var s=v.G
if(J.k(s.document.visibilityState,"visible"))this.a.b_(B.v)
else if(J.k(s.document.visibilityState,"hidden"))this.a.b_(B.ah)},
$S:1}
A.fA.prototype={
hG(a){return v.G.window.matchMedia(a)},
cP(a,b){var s=A.aJ(new A.k8(b)),r=this.a.aw(a,new A.k9(this,a))
r.a.addEventListener("change",s)
r.b.push(s)
b.$1(r.gkp())},
hg(a){var s,r=this.a.C(0,a)
if(r!=null){s=r.b
B.c.I(s,r.ghd())
B.c.K(s)}}}
A.k8.prototype={
$1(a){var s=a.matches
if(s==null)s=!1
this.a.$1(s)},
$S:4}
A.k9.prototype={
$0(){return new A.cj(this.a.hG(this.b),A.c([],t.bA))},
$S:46}
A.cj.prototype={
gkp(){var s=this.a,r=A.c1(s,"MediaQueryList")
if(!r)return!1
return s.matches},
he(a){this.a.removeEventListener("change",a)}}
A.h0.prototype={
jw(a,b){var s=this.a.b.h(0,a),r=s==null?null:s.gZ().a
switch(b.a){case 1:if(a!==this.ex(v.G.document.activeElement))if(r!=null)r.focus($.pj())
break
case 0:if(r!=null)r.blur()
break}},
gi4(){var s,r=this,q=r.f
if(q===$){s=A.ah(new A.lc(r))
r.f!==$&&A.Y()
r.f=s
q=s}return q},
gi5(){var s,r=this,q=r.r
if(q===$){s=A.ah(new A.ld(r))
r.r!==$&&A.Y()
r.r=s
q=s}return q},
ge2(){var s,r=this,q=r.w
if(q===$){s=A.ah(new A.le(r))
r.w!==$&&A.Y()
r.w=s
q=s}return q},
ge3(){var s,r=this,q=r.x
if(q===$){s=A.ah(new A.lf(r))
r.x!==$&&A.Y()
r.x=s
q=s}return q},
e0(a){var s,r=this,q=r.ex(a),p=r.c
if(q==p)return
if(q==null){p.toString
s=new A.cP(p,B.c6,B.c4)}else s=new A.cP(q,B.ae,r.d)
r.cM(p,!0)
r.cM(q,!1)
r.c=q
r.b.$1(s)},
ex(a){var s=$.ac().ga0().k7(a)
return s==null?null:s.a},
i7(a){var s=this,r=s.a.b.h(0,a),q=r==null?null:r.gZ().a
r=q==null
if(!r)q.addEventListener("focusin",s.gi4())
if(!r)q.addEventListener("focusout",s.gi5())
s.cM(a,!0)},
cM(a,b){var s,r
if(a==null)return
s=this.a.b.h(0,a)
r=s==null?null:s.gZ().a
if(r!=null){s=A.a0(b?0:-1)
s.toString
r.setAttribute("tabindex",s)}}}
A.lc.prototype={
$1(a){this.a.e0(a.target)},
$S:1}
A.ld.prototype={
$1(a){var s=v.G
if(s.document.hasFocus()&&!J.k(s.document.activeElement,s.document.body))return
this.a.e0(a.relatedTarget)},
$S:1}
A.le.prototype={
$1(a){var s=!1
if(A.c1(a,"KeyboardEvent")){s=a.shiftKey
if(s==null)s=!1}if(s)this.a.d=B.c5},
$S:1}
A.lf.prototype={
$1(a){this.a.d=B.ad},
$S:1}
A.fM.prototype={
jU(a){this.e.C(0,a)
this.d.C(0,a)
this.f.C(0,a)},
O(){var s,r,q=this,p=q.e,o=A.o(p).i("U<1>")
o=A.aP(new A.U(p,o),o.i("f.E"))
B.c.I(o,q.gjT())
q.c=new A.fc(A.j(t.f1,t.B),A.c([],t.E))
q.d.K(0)
p.K(0)
p=q.f
if(p.a>0){p.b=p.c=p.d=p.e=p.f=null
p.a=0
p.cn()}B.c.K(q.w)
B.c.K(q.r)
p=t.gO
p=A.aP(new A.dZ(q.x.a,p),p.i("f.E"))
o=p.length
s=0
for(;s<p.length;p.length===o||(0,A.M)(p),++s){r=p[s]
r.gjR().O()
r.gjR().gd2().remove()}q.x=new A.f3(A.c([],t.e))
q.y=null}}
A.fc.prototype={}
A.kA.prototype={
kU(){if(this.a==null){var s=A.ah(new A.kB())
this.a=s
v.G.document.addEventListener("touchstart",s)}}}
A.kB.prototype={
$1(a){},
$S:1}
A.kp.prototype={
hE(){if("PointerEvent" in v.G.window){var s=new A.lZ(A.j(t.S,t.hd),this,A.c([],t.cR))
s.fR()
return s}throw A.a(A.V("This browser does not support pointer events which are necessary to handle interactions with Flutter Web apps."))}}
A.f0.prototype={
kx(a,b){var s,r,q,p,o=this,n=null,m="pointerup"
if(!$.ac().c.c){b.slice(0)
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
q.a=new A.en([s[0],!0,r,A.aT(B.aD,q.giy())])},
iz(){if(!this.c)return
this.dU()},
dU(){var s,r,q,p,o=this.a.a
o[3].a2()
s=A.c([],t.I)
for(o=o[0],r=o.length,q=0;q<o.length;o.length===r||(0,A.M)(o),++q){p=o[q]
J.k(p.b.type,"pointerup")
B.c.aS(s,p.a)}s.slice(0)
$.ac()
A.eM(null,null,new A.cI())
this.a=null
this.c=!1}}
A.kr.prototype={
j(a){return"pointers:"+("PointerEvent" in v.G.window)}}
A.fz.prototype={}
A.lp.prototype={
ghq(){return $.rV().gkw()},
O(){var s,r,q,p
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.M)(s),++q){p=s[q]
p.b.removeEventListener(p.a,p.c)}B.c.K(s)},
jo(a,b,c){this.b.push(A.q1(b,new A.lq(c),null,a))},
aK(a,b){return this.ghq().$2(a,b)}}
A.lq.prototype={
$1(a){var s=$.Z
if((s==null?$.Z=A.aY():s).d8(a))this.a.$1(a)},
$S:1}
A.mt.prototype={
gib(){return this.a.b.c instanceof A.fl},
e4(a,b){if(b==null)return!1
return Math.abs(b- -3*a)>1},
ih(a){var s,r,q,p,o,n,m=this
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
if(c.ih(a)){s=B.J
r=-2}else{s=B.I
r=-1}q=a.deltaX
p=a.deltaY
switch(J.a3(a.deltaMode)){case 1:o=$.qX
if(o==null){o=v.G
n=A.ad(o.document,"div")
m=n.style
A.w(m,"font-size","initial")
A.w(m,"display","none")
o.document.body.append(n)
o=A.di(o.window,n).getPropertyValue("font-size")
if(B.a.t(o,"px"))l=A.uI(A.eO(o,"px",""))
else l=b
n.remove()
o=$.qX=l==null?16:l/4}q*=o
p*=o
break
case 2:o=c.a.b
q*=o.gfi().a
p*=o.gfi().b
break
case 0:if($.N().ga_()===B.q){o=$.aN()
m=o.gW()
q*=m
o=o.gW()
p*=o}break
default:break}k=A.c([],t.I)
o=c.a
m=o.b
j=A.rv(a,m,b)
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
g=$.aN()
e=g.gW()
g=g.gW()
d=a.buttons
d.toString
o.jz(k,J.a3(d),B.r,r,s,h*e,j.b*g,1,1,Math.exp(-p/200),B.bM,i,m)}else{i=a.timeStamp
i.toString
i=A.e1(i)
g=$.aN()
e=g.gW()
g=g.gW()
d=a.buttons
d.toString
o.jB(k,J.a3(d),B.r,r,s,new A.mu(c),h*e,j.b*g,1,1,q,p,B.bL,i,m)}c.c=a
c.d=s===B.J
return k},
i8(a){var s=this,r=$.Z
if(!(r==null?$.Z=A.aY():r).d8(a))return
s.f=s.e=!1
s.aK(a,s.hD(a))
if(A.xv()&&s.gib()){if(!(s.e&&!s.f))a.preventDefault()}else if(!s.e)a.preventDefault()}}
A.mu.prototype={
$1$allowPlatformDefault(a){var s=this.a
if(a)s.e=!0
else s.f=!0},
$0(){return this.$1$allowPlatformDefault(!1)},
$S:49}
A.b2.prototype={
j(a){return A.nq(this).j(0)+"(change: "+this.a.j(0)+", buttons: "+this.b+")"}}
A.cS.prototype={
fN(a,b){var s
if(this.a!==0)return this.dj(b)
s=(b===0&&a>-1?A.xa(a):b)&1073741823
this.a=s
return new A.b2(B.bJ,s)},
dj(a){var s=a&1073741823,r=this.a
if(r===0&&s!==0)return new A.b2(B.r,r)
this.a=s
return new A.b2(s===0?B.r:B.B,s)},
di(a){if(this.a!==0&&(a&1073741823)===0){this.a=0
return new A.b2(B.a9,0)}return null},
fO(a){if((a&1073741823)===0){this.a=0
return new A.b2(B.r,0)}return null},
fP(a){var s
if(this.a===0)return null
s=this.a=(a==null?0:a)&1073741823
if(s===0)return new A.b2(B.a9,s)
else return new A.b2(B.B,s)}}
A.lZ.prototype={
cu(a){return this.r.aw(a,new A.m0())},
ei(a){if(J.k(a.pointerType,"touch"))this.r.C(0,a.pointerId)},
cj(a,b,c,d){this.jo(a,b,new A.m_(this,d,c))},
ci(a,b,c){return this.cj(a,b,c,!0)},
fR(){var s=this,r=s.a.b,q=r.gZ().a
s.ci(q,"pointerdown",new A.m2(s))
r=r.c
s.ci(r.gcf(),"pointermove",new A.m3(s))
s.cj(q,"pointerleave",new A.m4(s),!1)
s.ci(r.gcf(),"pointerup",new A.m5(s))
s.cj(q,"pointercancel",new A.m6(s),!1)
s.b.push(A.q1("wheel",new A.m7(s),!1,q))},
cr(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i=c.pointerType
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
n=A.rv(c,o,d)
m=e==null?this.aO(c):e
l=$.aN()
k=l.gW()
l=l.gW()
j=p==null?0:p
r.d.jA(a,b.b,b.a,m,s,n.a*k,n.b*l,j,1,B.K,i/180*3.141592653589793,q,o.a)},
b8(a,b,c){return this.cr(a,b,c,null,null)},
hO(a){var s,r
if("getCoalescedEvents" in a){s=a.getCoalescedEvents()
s=B.c.eM(s,t.m)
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
A.m0.prototype={
$0(){return new A.cS()},
$S:50}
A.m_.prototype={
$1(a){var s,r,q,p,o,n,m,l,k
if(this.b){s=this.a.a.e
if(s!=null){r=a.getModifierState("Alt")
q=a.getModifierState("Control")
p=a.getModifierState("Meta")
o=a.getModifierState("Shift")
n=a.timeStamp
n.toString
m=$.tl()
l=$.tm()
k=$.po()
s.bM(m,l,k,r?B.m:B.j,n)
m=$.pw()
l=$.px()
k=$.pp()
s.bM(m,l,k,q?B.m:B.j,n)
r=$.ps()
m=$.pt()
l=$.pq()
s.bM(r,m,l,p?B.m:B.j,n)
r=$.tn()
q=$.to()
m=$.pr()
s.bM(r,q,m,o?B.m:B.j,n)}}this.c.$1(a)},
$S:1}
A.m2.prototype={
$1(a){var s,r,q=this.a,p=q.aO(a),o=A.c([],t.I),n=q.cu(p),m=a.buttons
m.toString
s=n.di(J.a3(m))
if(s!=null)q.b8(o,s,a)
m=J.a3(a.button)
r=a.buttons
r.toString
q.b8(o,n.fN(m,J.a3(r)),a)
q.aK(a,o)
if(J.k(a.target,q.a.b.gZ().a)){a.preventDefault()
A.aT(B.y,new A.m1(q))}},
$S:4}
A.m1.prototype={
$0(){$.ac().gcO().jw(this.a.a.b.a,B.ae)},
$S:0}
A.m3.prototype={
$1(a){var s,r,q,p,o=this.a,n=o.aO(a),m=o.cu(n),l=A.c([],t.I)
for(s=J.ai(o.hO(a));s.m();){r=s.gn()
q=r.buttons
q.toString
p=m.di(J.a3(q))
if(p!=null)o.cr(l,p,r,a.target,n)
q=r.buttons
q.toString
o.cr(l,m.dj(J.a3(q)),r,a.target,n)}o.aK(a,l)},
$S:4}
A.m4.prototype={
$1(a){var s,r=this.a,q=r.cu(r.aO(a)),p=A.c([],t.I),o=a.buttons
o.toString
s=q.fO(J.a3(o))
if(s!=null){r.b8(p,s,a)
r.aK(a,p)}},
$S:4}
A.m5.prototype={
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
A.m6.prototype={
$1(a){var s,r=this.a,q=r.aO(a),p=r.r
if(p.A(q)){s=A.c([],t.I)
p.h(0,q).a=0
r.ei(a)
r.b8(s,new A.b2(B.a8,0),a)
r.aK(a,s)}},
$S:4}
A.m7.prototype={
$1(a){this.a.i8(a)},
$S:1}
A.cV.prototype={}
A.lN.prototype={
bW(a,b,c){return this.a.aw(a,new A.lO(b,c))}}
A.lO.prototype={
$0(){return new A.cV(this.a,this.b)},
$S:39}
A.kq.prototype={
dX(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1){var s,r=$.b5().a.h(0,c),q=r.b,p=r.c
r.b=j
r.c=k
s=r.a
if(s==null)s=0
return A.q4(a,b,c,d,e,f,!1,h,i,j-q,k-p,j,k,l,s,m,n,o,a0,a1,a2,a3,a4,a5,a6,a7,a8,!1,a9,b0,b1)},
aN(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6){return this.dX(a,b,c,d,e,f,g,null,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6)},
cB(a,b,c){var s=$.b5().a.h(0,a)
return s.b!==b||s.c!==c},
ao(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9){var s,r=$.b5().a.h(0,c),q=r.b,p=r.c
r.b=i
r.c=j
s=r.a
if(s==null)s=0
return A.q4(a,b,c,d,e,f,!1,null,h,i-q,j-p,i,j,k,s,l,m,n,o,a0,a1,a2,a3,a4,a5,B.K,a6,!0,a7,a8,a9)},
cU(a,b,c,d,e,f,g,h,i,j,k,l,m,a0,a1,a2,a3){var s,r,q,p,o,n=this
if(a0===B.K)switch(c.a){case 1:$.b5().bW(d,g,h)
a.push(n.aN(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
break
case 3:s=$.b5()
r=s.a.A(d)
s.bW(d,g,h)
if(!r)a.push(n.ao(b,B.G,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.aN(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
s.b=b
break
case 4:s=$.b5()
r=s.a.A(d)
s.bW(d,g,h).a=$.qG=$.qG+1
if(!r)a.push(n.ao(b,B.G,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
if(n.cB(d,g,h))a.push(n.ao(0,B.r,d,0,0,e,!1,0,g,h,0,0,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.aN(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
s.b=b
break
case 5:a.push(n.aN(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
$.b5().b=b
break
case 6:case 0:s=$.b5()
q=s.a
p=q.h(0,d)
p.toString
if(c===B.a8){g=p.b
h=p.c}if(n.cB(d,g,h))a.push(n.ao(s.b,B.B,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.aN(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
if(e===B.H){a.push(n.ao(0,B.bI,d,0,0,e,!1,0,g,h,0,0,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
q.C(0,d)}break
case 2:s=$.b5().a
o=s.h(0,d)
a.push(n.aN(b,c,d,0,0,e,!1,0,o.b,o.c,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
s.C(0,d)
break
case 7:case 8:case 9:break}else switch(a0.a){case 1:case 2:case 3:s=$.b5()
r=s.a.A(d)
s.bW(d,g,h)
if(!r)a.push(n.ao(b,B.G,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
if(n.cB(d,g,h))if(b!==0)a.push(n.ao(b,B.B,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
else a.push(n.ao(b,B.r,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.dX(b,c,d,0,0,e,!1,f,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
break
case 0:break
case 4:break}},
jz(a,b,c,d,e,f,g,h,i,j,k,l,m){return this.cU(a,b,c,d,e,null,f,g,h,i,j,0,0,k,0,l,m)},
jB(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o){return this.cU(a,b,c,d,e,f,g,h,i,j,1,k,l,m,0,n,o)},
jA(a,b,c,d,e,f,g,h,i,j,k,l,m){return this.cU(a,b,c,d,e,null,f,g,h,i,1,0,0,j,k,l,m)}}
A.oN.prototype={}
A.kv.prototype={
ha(a){$.bK.push(new A.kw(this))},
O(){var s,r
for(s=this.a,r=new A.cA(s,s.r,s.e);r.m();)s.h(0,r.d).a2()
s.K(0)
$.fP=null},
f1(a){var s,r,q,p,o,n=this,m=A.c1(a,"KeyboardEvent")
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
if(q)r.l(0,m,A.aT(B.Y,new A.kx(n,m,s)))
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
o=A.a9(["type",a.type,"keymap","web","code",a.code,"key",a.key,"location",J.a3(a.location),"metaState",n.b,"keyCode",J.a3(a.keyCode)],t.N,t.z)
$.ac().c0("flutter/keyevent",B.u.cY(o),new A.ky(s))}}
A.kw.prototype={
$0(){this.a.O()},
$S:0}
A.kx.prototype={
$0(){var s,r,q=this.a
q.a.C(0,this.b)
s=this.c.a
r=A.a9(["type","keyup","keymap","web","code",s.code,"key",s.key,"location",J.a3(s.location),"metaState",q.b,"keyCode",J.a3(s.keyCode)],t.N,t.z)
$.ac().c0("flutter/keyevent",B.u.cY(r),A.wd())},
$S:0}
A.ky.prototype={
$1(a){var s
if(a==null)return
if(A.mx(t.a.a(B.u.eV(a)).h(0,"handled"))){s=this.a.a
s.preventDefault()
s.stopPropagation()}},
$S:13}
A.dP.prototype={
aZ(){this.j1()},
j1(){var s,r,q,p,o,n=this,m=$.ac(),l=m.ga0()
for(s=l.b,s=new A.cB(s,s.r,s.e),r=n.d;s.m();){q=s.d.a
p=m.ga0().b.h(0,q)
q=p.a
o=n.a
o===$&&A.I()
r.l(0,q,o.cX(p))}m=l.d
new A.P(m,A.o(m).i("P<1>")).a5(n.giC())
m=l.e
new A.P(m,A.o(m).i("P<1>")).a5(n.giE())},
iD(a){var s=$.ac().ga0().b.h(0,a),r=s.a,q=this.a
q===$&&A.I()
this.d.l(0,r,q.cX(s))},
iF(a){var s,r,q,p,o,n,m=this.d
if(!m.A(a))return
s=m.C(0,a)
r=s.e
if(r===$){m=A.c([],t.E)
q=t.S
p=t.t
o=A.c([],p)
p=A.c([],p)
n=A.c([],t.e)
s.e!==$&&A.Y()
r=s.e=new A.fM(new A.fc(A.j(t.f1,t.B),m),A.j(q,t.gT),A.j(q,t.bG),A.dz(q),o,p,new A.f3(n))}r.O()}}
A.eU.prototype={
S(){return"Assertiveness."+this.b}}
A.hU.prototype={}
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
if(J.pD(b)!==A.nq(this))return!1
return b instanceof A.dj&&b.a===this.a},
gB(a){return B.b.gB(this.a)},
cW(a,b,c,d){var s=this.a
if(a!=null)s|=1
if(b!=null)s=b?s|4:s&4294967291
if(d!=null)s=d?s|16:s&4294967279
if(c!=null)s=c?s|32:s&4294967263
return new A.dj(s)},
jD(a){return this.cW(null,null,a,null)},
jG(a,b){return this.cW(null,a,null,b)},
jC(a){return this.cW(a,null,null,null)}}
A.ds.prototype={
S(){return"GestureMode."+this.b}}
A.je.prototype={
sdn(a){var s,r,q
if(this.b)return
s=$.ac()
r=s.c
s.c=r.cV(r.a.jC(!0))
A.bt(null,null)
this.b=!0
s=$.ac()
r=this.b
q=s.c
if(r!==q.c)s.c=q.jF(r)},
i_(){var s=this,r=s.r
if(r==null){r=s.r=new A.eS(s.c)
r.d=new A.ji(s)}return r},
d8(a){var s,r,q,p,o,n,m=this
if(B.c.t(B.bo,a.type)){s=m.i_()
s.toString
r=m.c.$0()
q=r.b
p=B.b.a7(q,1000)
o=B.b.V(q-p,1000)
n=r.a
r=r.c
s.sjI(new A.O(A.dg(n+o+500,p,r),p,r))
if(m.f!==B.Z){m.f=B.Z
m.e8()}}return m.d.a.fT(a)},
e8(){var s,r
for(s=this.w,r=0;!1;++r)s[r].$1(this.f)}}
A.jj.prototype={
$0(){return new A.O(Date.now(),0,!1)},
$S:105}
A.ji.prototype={
$0(){var s=this.a
if(s.f===B.D)return
s.f=B.D
s.e8()},
$S:0}
A.jf.prototype={
h7(a,b){$.bK.push(new A.jh(this))},
hU(){var s,r,q,p,o,n,m=this,l=t.fF,k=A.dz(l)
for(r=m.w,q=r.length,p=0;p<r.length;r.length===q||(0,A.M)(r),++p)r[p].l2(new A.jg(m,k))
for(r=A.qA(k,k.r,k.$ti.c),q=m.e,o=r.$ti.c;r.m();){n=r.d
if(n==null)n=o.a(n)
q.C(0,n.gke())
n.O()}m.w=A.c([],t.q)
m.r=A.j(t.S,l)
try{l=m.x
r=l.length
if(r!==0){for(p=0;p<l.length;l.length===r||(0,A.M)(l),++p){s=l[p]
s.$0()}m.x=A.c([],t.c)}}finally{}},
kO(){var s,r=this,q=r.e,p=A.o(q).i("U<1>"),o=A.aP(new A.U(q,p),p.i("f.E")),n=o.length
for(s=0;s<n;++s)q.h(0,o[s])
r.hU()
r.c=null
q.K(0)
r.r.K(0)
B.c.K(r.w)
B.c.K(r.x)}}
A.jh.prototype={
$0(){},
$S:0}
A.jg.prototype={
$1(a){this.a.r.h(0,a.gke())
this.b.v(0,a)
return!0},
$S:53}
A.kF.prototype={}
A.kE.prototype={
fT(a){var s=A.c1(a,"KeyboardEvent")
if(s)if(J.k(a.key,"Tab"))return!0
if(!this.gf8())return!0
else return this.ca(a)},
geC(){var s,r=this,q=r.a
if(q===$){s=r.ec()
r.a!==$&&A.Y()
r.a=s
q=s}return q}}
A.iV.prototype={
gf8(){return this.b!=null},
ca(a){var s,r=this
if(r.b==null)return!0
s=$.Z
if((s==null?$.Z=A.aY():s).b)return!0
if(!B.bP.t(0,a.type))return!0
if(!J.k(a.target,r.b))return!0
s=$.Z;(s==null?$.Z=A.aY():s).sdn(!0)
s=r.b
if(s!=null)s.remove()
r.b=null
return!1},
ec(){var s,r,q=this.b=A.ad(v.G.document,"flt-semantics-placeholder")
q.addEventListener("click",A.ah(new A.iW(this)),!0)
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
A.iW.prototype={
$1(a){this.a.ca(a)},
$S:1}
A.kc.prototype={
gf8(){return this.c!=null},
ca(a){var s,r,q,p,o,n,m,l,k,j,i=this
if(i.c==null)return!0
if(i.e){if($.N().ga4()!==B.p||J.k(a.type,"touchend")||J.k(a.type,"pointerup")||J.k(a.type,"click"))i.O()
return!0}s=$.Z
if((s==null?$.Z=A.aY():s).b)return!0
if(++i.d>=20)return i.e=!0
if(!B.bQ.t(0,a.type))return!0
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
k=r.ba().a-(s+(p-o)/2)
j=r.ba().b-(n+(m-l)/2)
if(k*k+j*j<1){i.e=!0
i.b=A.aT(B.aE,new A.ke(i))
return!1}return!0},
ec(){var s,r,q=this.c=A.ad(v.G.document,"flt-semantics-placeholder")
q.addEventListener("click",A.ah(new A.kd(this)),!0)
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
A.ke.prototype={
$0(){this.a.O()
var s=$.Z;(s==null?$.Z=A.aY():s).sdn(!0)},
$S:0}
A.kd.prototype={
$1(a){this.a.ca(a)},
$S:1}
A.kG.prototype={}
A.kb.prototype={
j(a){return A.nq(this).j(0)+"("+this.a+", "+A.d(this.b)+")"}}
A.ko.prototype={
j(a){return"PlatformException("+this.a+", "+A.d(this.b)+", "+A.d(this.c)+")"}}
A.jE.prototype={
cY(a){return J.pB(B.k.gaD(B.C.aW(B.e.jV(a))))},
eV(a){return B.e.aF(B.M.aW(J.ot(B.a4.gaD(a))))}}
A.jF.prototype={
jX(a){return B.u.cY(A.a9(["method",a.a,"args",a.b],t.N,t.z))},
jK(a){var s,r,q=null,p=B.u.eV(a)
if(!t.j.b(p))throw A.a(A.W("Expected envelope List, got "+A.d(p),q,q))
s=J.at(p)
if(s.gk(p)===1)return s.h(p,0)
r=!1
if(s.gk(p)===3)if(typeof s.h(p,0)=="string")r=s.h(p,1)==null||typeof s.h(p,1)=="string"
if(r)throw A.a(new A.ko(A.aH(s.h(p,0)),A.aI(s.h(p,1)),s.h(p,2)))
throw A.a(A.W("Invalid envelope: "+A.d(p),q,q))}}
A.iH.prototype={}
A.fm.prototype={}
A.kz.prototype={}
A.iS.prototype={}
A.jA.prototype={}
A.hV.prototype={}
A.jk.prototype={}
A.kX.prototype={
ku(a){$.ac().c0("flutter/textinput",B.R.jX(new A.kb("TextInputClient.onFocusReceived",[a])),new A.kY())}}
A.kY.prototype={
$1(a){if(a==null)return
if(!A.mx(B.R.jK(a)))$.aX().$1("Text input client did not acquire focus after platform focus received.")},
$S:13}
A.fo.prototype={
h8(){var s,r,q,p,o,n,m,l,k,j
if($.N().ga_()===B.o){for(s=$.ac().ga0(),r=s.b,q=new A.cB(r,r.r,r.e),p=A.r_,o=this.ge1(),n=t.H,m=t.m;q.m();){l=r.h(0,q.d.a).gZ()
k=$.x.eJ(o,n,m)
if(typeof k=="function")A.ao(A.aw("Attempting to rewrap a JS function.",null))
j=function(a,b){return function(c){return a(b,c,arguments.length)}}(p,k)
j[$.eP()]=k
l.e.addEventListener("focusin",j)}s=s.d
new A.P(s,A.o(s).i("P<1>")).a5(this.ghi())}},
gfX(){var s,r,q,p=this,o=null,n=p.f
if(n===$){s=$.Z
if((s==null?$.Z=A.aY():s).b){s=A.uS(p)
r=s}else{if($.N().ga_()===B.o)q=new A.jA(p,A.j(t.N,t.i),A.c([],t.V),$,$,$,o,o)
else if($.N().ga_()===B.E)q=new A.hV(p,A.j(t.N,t.i),A.c([],t.V),$,$,$,o,o)
else if($.N().ga4()===B.p)q=new A.kz(p,A.j(t.N,t.i),A.c([],t.V),$,$,$,o,o)
else q=$.N().ga4()===B.t?new A.jk(p,A.j(t.N,t.i),A.c([],t.V),$,$,$,o,o):A.uf(p)
r=q}p.f!==$&&A.Y()
n=p.f=r}return n},
hj(a){$.ac().ga0().b.h(0,a).gZ().e.addEventListener("focusin",A.ah(this.ge1()))},
i3(a){var s,r=a.target
if(r==null)return
if(r.classList.contains("flt-text-editing")){s=this.a;(s===$?this.a=new A.kX():s).ku(null)}}}
A.eV.prototype={
M(a,b){if(b==null)return!1
return b instanceof A.eV&&b.a===this.a&&b.b===this.b},
gB(a){return A.by(this.a,this.b,B.i,B.i)},
j(a){return"BitmapSize("+this.a+", "+this.b+")"}}
A.iI.prototype={
h5(a,b){var s=this,r=b.a5(new A.iJ(s))
s.d=r
r=A.rx(new A.iK(s))
s.c=r
r.observe(s.b)},
D(){var s,r=this
r.ds()
s=r.c
s===$&&A.I()
s.disconnect()
s=r.d
s===$&&A.I()
if(s!=null)s.a2()
r.e.D()},
gfc(){var s=this.e
return new A.P(s,A.o(s).i("P<1>"))},
eQ(){var s=$.aN().gW(),r=this.b
return new A.bh(r.clientWidth*s,r.clientHeight*s)},
eP(a,b){return B.av}}
A.iJ.prototype={
$1(a){this.a.e.v(0,null)},
$S:54}
A.iK.prototype={
$2(a,b){var s,r,q,p
for(s=a.$ti,r=new A.b1(a,a.gk(0),s.i("b1<y.E>")),q=this.a.e,s=s.i("y.E");r.m();){p=r.d
if(p==null)s.a(p)
if(!q.gb9())A.ao(q.b6())
q.aR(null)}},
$S:30}
A.f6.prototype={
D(){}}
A.fk.prototype={
iH(a){this.c.v(0,null)},
D(){this.ds()
var s=this.b
s===$&&A.I()
s.b.removeEventListener(s.a,s.c)
this.c.D()},
gfc(){var s=this.c
return new A.P(s,A.o(s).i("P<1>"))},
eQ(){var s,r,q,p=A.e4("windowInnerWidth"),o=A.e4("windowInnerHeight"),n=v.G,m=n.window.visualViewport,l=$.aN().gW()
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
o.b=n*l}return new A.bh(p.ba(),o.ba())},
eP(a,b){var s=$.aN().gW(),r=v.G,q=r.window.visualViewport,p=A.e4("windowInnerHeight")
if(q!=null)if($.N().ga_()===B.o&&!b)p.b=r.document.documentElement.clientHeight*s
else{r=q.height
r.toString
p.b=r*s}else{r=r.window.innerHeight
r.toString
p.b=r*s}p.ba()
return new A.h2()}}
A.f8.prototype={
en(){var s,r=this,q=v.G.window,p=r.b
r.d=q.matchMedia("(resolution: "+A.d(p)+"dppx)")
q=r.d
q===$&&A.I()
p=A.ah(r.gis())
s=A.a0(A.a9(["once",!0,"passive",!0],t.N,t.K))
s.toString
q.addEventListener("change",p,s)},
it(a){var s=this,r=s.a.gW()
s.b=r
s.c.v(0,r)
s.en()}}
A.j_.prototype={
dq(a){var s=this.r
if(a!==s){if(s!=null)s.remove()
this.r=a
this.d.append(a)}}}
A.iL.prototype={
gcf(){var s=this.b
s===$&&A.I()
return s},
eI(a){A.w(a.style,"width","100%")
A.w(a.style,"height","100%")
A.w(a.style,"display","block")
A.w(a.style,"overflow","hidden")
A.w(a.style,"position","relative")
A.w(a.style,"touch-action","none")
this.a.appendChild(a)
$.os()
this.b!==$&&A.or()
this.b=a},
gd2(){return this.a}}
A.fl.prototype={
gcf(){return v.G.window},
eI(a){var s=a.style
A.w(s,"position","absolute")
A.w(s,"top","0")
A.w(s,"right","0")
A.w(s,"bottom","0")
A.w(s,"left","0")
this.a.append(a)
$.os()},
hn(){var s,r,q,p
for(s=v.G,r=s.document.head.querySelectorAll('meta[name="viewport"]'),q=new A.cf(r,t.cl);q.m();)A.ab(r.item(q.b)).remove()
p=A.ad(s.document,"meta")
r=A.a0("")
r.toString
p.setAttribute("flt-viewport",r)
p.name="viewport"
p.content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no"
s.document.head.append(p)
$.os()},
gd2(){return this.a}}
A.fi.prototype={
fl(a,b){var s=a.a
this.b.l(0,s,a)
if(b!=null)this.c.l(0,s,b)
this.d.v(0,s)
return a},
kM(a){return this.fl(a,null)},
eX(a){var s,r=this.b,q=r.h(0,a)
if(q==null)return null
r.C(0,a)
s=this.c.C(0,a)
this.e.v(0,a)
q.O()
return s},
k7(a){var s,r=a==null?null:a.closest("flutter-view[flt-view-id]")
if(r==null)return null
s=r.getAttribute("flt-view-id")
s.toString
return this.b.h(0,A.fO(s,null))}}
A.jw.prototype={}
A.mX.prototype={
$0(){return null},
$S:55}
A.lg.prototype={
ah(a){return this.ko(a)},
ko(a0){var s=0,r=A.t(t.x),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a
var $async$ah=A.u(function(a1,a2){if(a1===1)return A.p(a2,r)
for(;;)switch(s){case 0:b=A.c([],t.c8)
for(o=a0.a,n=o.length,m=0;m<o.length;o.length===n||(0,A.M)(o),++m){l=o[m]
for(k=l.b,j=k.length,i=0;i<k.length;k.length===j||(0,A.M)(k),++i)b.push(new A.lh(p,k[i],l).$0())}h=A.c([],t.s)
g=A.j(t.N,t._)
a=J
s=3
return A.i(A.jt(b,t.e7),$async$ah)
case 3:o=a.ai(a2)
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
K(a){v.G.document.fonts.clear()},
bF(a,b,c){return this.ii(a,b,c)},
ii(a,b,c){var s=0,r=A.t(t.gX),q,p=2,o=[],n=this,m,l,k,j,i
var $async$bF=A.u(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:p=4
s=7
return A.i(n.bG(a,b,c),$async$bF)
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
bG(a,b,c){return this.ij(a,b,c)},
ij(a,b,c){var s=0,r=A.t(t.m),q,p=2,o=[],n,m,l,k,j
var $async$bG=A.u(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:p=4
l=$.hH
n=A.xe(a,"url("+l.ce(b)+")",c)
s=7
return A.i(A.u1(n),$async$bG)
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
l=A.ud(b,m)
throw A.a(l)
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bG,r)}}
A.lh.prototype={
$0(){var s=0,r=A.t(t.e7),q,p=this,o,n,m,l
var $async$$0=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:o=p.b
n=o.a
m=A
l=n
s=3
return A.i(p.a.bF(p.c.a,n,o.b),$async$$0)
case 3:q=new m.bq(l,b)
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$$0,r)},
$S:56}
A.bv.prototype={
dw(a,b,c,d){var s,r,q,p=this,o=p.c,n=p.gZ().a
o.eI(n)
s=$.oE
s=s==null?null:s.gcs()
s=new A.kp(p,new A.kq(),s)
r=$.N().ga4()===B.p&&$.N().ga_()===B.o
if(r){r=$.rU()
s.a=r
r.kU()}s.f=s.hE()
p.z!==$&&A.or()
p.z=s
s=p.ch.gfc().a5(p.gi0())
p.d!==$&&A.or()
p.d=s
q=p.r
if(q===$){o=o.gd2()
p.r!==$&&A.Y()
q=p.r=new A.jw(n,o)}$.eQ()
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
$.bK.push(p.gbV())},
O(){var s,r,q=this
if(q.f)return
q.f=!0
s=q.d
s===$&&A.I()
s.a2()
q.ch.D()
s=q.z
s===$&&A.I()
r=s.f
r===$&&A.I()
r.O()
s=s.a
if(s!=null){r=s.a
if(r!=null){v.G.document.removeEventListener("touchstart",r)
s.a=null}}q.gZ().a.remove()
$.eQ()
$.tO.K(0)
q.gdm().kO()},
gZ(){var s,r,q,p,o,n,m,l,k="flutter-view",j=this.y
if(j===$){s=$.aN().gW()
r=v.G
q=A.ad(r.document,k)
p=A.ad(r.document,"flt-glass-pane")
o=A.a0(A.a9(["mode","open","delegatesFocus",!1],t.N,t.z))
o.toString
o=p.attachShadow(o)
n=A.ad(r.document,"flt-scene-host")
m=A.ad(r.document,"flt-text-editing-host")
l=A.ad(r.document,"flt-semantics-host")
q.appendChild(p)
q.appendChild(m)
q.appendChild(l)
o.append(n)
A.qh(k,q,"flt-text-editing-stylesheet",A.aK().gfa())
A.qh("",o,"flt-internals-stylesheet",A.aK().gfa())
o=A.aK().b
r=o==null?null:o.debugShowSemanticsNodes
if(r==null)r=!1
A.w(n.style,"pointer-events","none")
if(r)A.w(n.style,"opacity","0.3")
r=l.style
A.w(r,"position","absolute")
A.w(r,"transform-origin","0 0 0")
A.w(l.style,"transform","scale("+A.d(1/s)+")")
this.y!==$&&A.Y()
j=this.y=new A.j_(q,n,m,l)}return j},
gdm(){var s,r=this,q=r.as
if(q===$){s=A.u6(r.a,r.gZ().f)
r.as!==$&&A.Y()
r.as=s
q=s}return q},
gfi(){var s=this.at
return s==null?this.at=this.dM():s},
dM(){var s=this.ch.eQ()
return s},
i1(a){var s,r=this,q=r.gZ(),p=$.aN().gW()
A.w(q.f.style,"transform","scale("+A.d(1/p)+")")
s=r.dM()
if(!B.ac.t(0,$.N().ga_()))$.pz()
r.at=s
r.hz(!1)
r.b.d4()},
hz(a){this.ch.eP(this.at.b,a)}}
A.hc.prototype={}
A.cw.prototype={
O(){this.fZ()
var s=this.CW
if(s!=null)s.O()}}
A.h2.prototype={}
A.ha.prototype={}
A.hD.prototype={}
A.oC.prototype={}
J.H.prototype={
M(a,b){return a===b},
gB(a){return A.cJ(a)},
j(a){return"Instance of '"+A.fN(a)+"'"},
gJ(a){return A.as(A.p4(this))}}
J.ft.prototype={
j(a){return String(a)},
gB(a){return a?519018:218159},
gJ(a){return A.as(t.y)},
$iK:1,
$iD:1}
J.dt.prototype={
M(a,b){return null==b},
j(a){return"null"},
gB(a){return 0},
$iK:1,
$iE:1}
J.dv.prototype={$ih:1}
J.bx.prototype={
gB(a){return 0},
gJ(a){return B.bZ},
j(a){return String(a)}}
J.fL.prototype={}
J.bD.prototype={}
J.ag.prototype={
j(a){var s=a[$.rP()]
if(s==null)s=a[$.eP()]
if(s==null)return this.h_(a)
return"JavaScript function for "+J.A(s)}}
J.c3.prototype={
gB(a){return 0},
j(a){return String(a)}}
J.c4.prototype={
gB(a){return 0},
j(a){return String(a)}}
J.m.prototype={
eM(a,b){return new A.bS(a,A.aV(a).i("@<1>").G(b).i("bS<1,2>"))},
v(a,b){a.$flags&1&&A.a1(a,29)
a.push(b)},
C(a,b){var s
a.$flags&1&&A.a1(a,"remove",1)
for(s=0;s<a.length;++s)if(J.k(a[s],b)){a.splice(s,1)
return!0}return!1},
a6(a,b){a.$flags&1&&A.a1(a,16)
this.iR(a,b,!0)},
iR(a,b,c){var s,r,q,p=[],o=a.length
for(s=0;s<o;++s){r=a[s]
if(!b.$1(r))p.push(r)
if(a.length!==o)throw A.a(A.T(a))}q=p.length
if(q===o)return
this.sk(a,q)
for(s=0;s<p.length;++s)a[s]=p[s]},
dh(a,b){return new A.aU(a,b,A.aV(a).i("aU<1>"))},
aS(a,b){var s
a.$flags&1&&A.a1(a,"addAll",2)
if(Array.isArray(b)){this.hh(a,b)
return}for(s=J.ai(b);s.m();)a.push(s.gn())},
hh(a,b){var s,r=b.length
if(r===0)return
if(a===b)throw A.a(A.T(a))
for(s=0;s<r;++s)a.push(b[s])},
K(a){a.$flags&1&&A.a1(a,"clear","clear")
a.length=0},
I(a,b){var s,r=a.length
for(s=0;s<r;++s){b.$1(a[s])
if(a.length!==r)throw A.a(A.T(a))}},
ab(a,b,c){return new A.aj(a,b,A.aV(a).i("@<1>").G(c).i("aj<1,2>"))},
ag(a,b){var s,r=A.c6(a.length,"",!1,t.N)
for(s=0;s<a.length;++s)r[s]=A.d(a[s])
return r.join(b)},
fq(a,b){return A.dU(a,0,A.eL(b,"count",t.S),A.aV(a).c)},
a8(a,b){return A.dU(a,b,null,A.aV(a).c)},
k9(a,b,c){var s,r,q=a.length
for(s=b,r=0;r<q;++r){s=c.$2(s,a[r])
if(a.length!==q)throw A.a(A.T(a))}return s},
ka(a,b,c){return this.k9(a,b,c,t.z)},
N(a,b){return a[b]},
gT(a){if(a.length>0)return a[0]
throw A.a(A.b0())},
gd5(a){var s=a.length
if(s>0)return a[s-1]
throw A.a(A.b0())},
b1(a,b,c){a.$flags&1&&A.a1(a,18)
A.bf(b,c,a.length)
a.splice(b,c-b)},
U(a,b,c,d,e){var s,r,q,p,o
a.$flags&2&&A.a1(a,5)
A.bf(b,c,a.length)
s=c-b
if(s===0)return
A.aF(e,"skipCount")
if(t.j.b(d)){r=d
q=e}else{r=J.hT(d,e).de(0,!1)
q=0}p=J.at(r)
if(q+s>p.gk(r))throw A.a(A.pW())
if(q<b)for(o=s-1;o>=0;--o)a[b+o]=p.h(r,q+o)
else for(o=0;o<s;++o)a[b+o]=p.h(r,q+o)},
cR(a,b){var s,r=a.length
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
gJ(a){return A.as(A.aV(a))},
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
J.jG.prototype={}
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
eB(a){return Math.abs(a)},
bq(a){var s
if(a>=-2147483648&&a<=2147483647)return a|0
if(isFinite(a)){s=a<0?Math.ceil(a):Math.floor(a)
return s+0}throw A.a(A.V(""+a+".toInt()"))},
eZ(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw A.a(A.V(""+a+".floor()"))},
fo(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.a(A.V(""+a+".round()"))},
az(a,b){var s,r
if(b>20)throw A.a(A.a5(b,0,20,"fractionDigits",null))
s=a.toFixed(b)
if(a===0)r=1/a<0
else r=!1
if(r)return"-"+s
return s},
c9(a,b){var s,r,q,p
if(b<2||b>36)throw A.a(A.a5(b,2,36,"radix",null))
s=a.toString(b)
if(s.charCodeAt(s.length-1)!==41)return s
r=/^([\da-z]+)(?:\.([\da-z]+))?\(e\+(\d+)\)$/.exec(s)
if(r==null)A.ao(A.V("Unexpected toString result: "+s))
s=r[1]
q=+r[3]
p=r[2]
if(p!=null){s+=p
q-=p.length}return s+B.a.cg("0",q)},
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
return this.eq(a,b)},
V(a,b){return(a|0)===a?a/b|0:this.eq(a,b)},
eq(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.a(A.V("Result of truncating division is "+A.d(s)+": "+A.d(a)+" ~/ "+b))},
fS(a,b){if(b<0)throw A.a(A.eK(b))
return b>31?0:a<<b>>>0},
bL(a,b){var s
if(a>0)s=this.em(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
j2(a,b){if(0>b)throw A.a(A.eK(b))
return this.em(a,b)},
em(a,b){return b>31?0:a>>>b},
aJ(a,b){return a>b},
gJ(a){return A.as(t.n)},
$iL:1}
J.cy.prototype={
eB(a){return Math.abs(a)},
gJ(a){return A.as(t.S)},
$iK:1,
$ie:1}
J.du.prototype={
gJ(a){return A.as(t.i)},
$iK:1}
J.c2.prototype={
cQ(a,b,c){var s=b.length
if(c>s)throw A.a(A.a5(c,0,s,null,null))
return new A.hw(b,a,c)},
eE(a,b){return this.cQ(a,b,0)},
jZ(a,b){var s=b.length,r=a.length
if(s>r)return!1
return b===this.R(a,r-s)},
fU(a,b){var s
if(typeof b=="string")return A.c(a.split(b),t.s)
else{if(b instanceof A.fu){s=b.e
s=!(s==null?b.e=b.hy():s)}else s=!1
if(s)return A.c(a.split(b.b),t.s)
else return this.hH(a,b)}},
b2(a,b,c,d){var s=A.bf(b,c,a.length)
return A.rL(a,b,s,d)},
hH(a,b){var s,r,q,p,o,n,m=A.c([],t.s)
for(s=J.tx(b,a),s=s.gq(s),r=0,q=1;s.m();){p=s.gn()
o=p.gdr()
n=p.gcZ()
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
p(a,b,c){return a.substring(b,A.bf(b,c,a.length))},
R(a,b){return this.p(a,b,null)},
a3(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(p.charCodeAt(0)===133){s=J.ul(p,1)
if(s===o)return""}else s=0
r=o-1
q=p.charCodeAt(r)===133?J.um(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
cg(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.a(B.at)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
b0(a,b,c){var s=b-a.length
if(s<=0)return a
return this.cg(c,s)+a},
aX(a,b,c){var s
if(c<0||c>a.length)throw A.a(A.a5(c,0,a.length,null,null))
s=a.indexOf(b,c)
return s},
bZ(a,b){return this.aX(a,b,0)},
t(a,b){return A.y1(a,b,0)},
j(a){return a},
gB(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gJ(a){return A.as(t.N)},
gk(a){return a.length},
$iK:1,
$ib:1}
A.bF.prototype={
gq(a){return new A.eY(J.ai(this.gaa()),A.o(this).i("eY<1,2>"))},
gk(a){return J.aa(this.gaa())},
gu(a){return J.ou(this.gaa())},
gF(a){return J.hS(this.gaa())},
a8(a,b){var s=A.o(this)
return A.iz(J.hT(this.gaa(),b),s.c,s.y[1])},
N(a,b){return A.o(this).y[1].a(J.hQ(this.gaa(),b))},
gT(a){return A.o(this).y[1].a(J.hR(this.gaa()))},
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
sk(a,b){J.tE(this.a,b)},
v(a,b){J.eR(this.a,this.$ti.c.a(b))},
a6(a,b){J.tD(this.a,new A.lw(this,b))},
U(a,b,c,d,e){var s=this.$ti
J.tF(this.a,b,c,A.iz(d,s.y[1],s.c),e)},
b3(a,b,c,d){return this.U(0,b,c,d,0)},
b1(a,b,c){J.pE(this.a,b,c)},
$il:1,
$iv:1}
A.lw.prototype={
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
I(a,b){this.a.I(0,new A.iB(this,b))},
gL(){var s=this.$ti
return A.iz(this.a.gL(),s.c,s.y[2])},
gad(){var s=this.$ti
return A.iz(this.a.gad(),s.y[1],s.y[3])},
gk(a){var s=this.a
return s.gk(s)},
gu(a){var s=this.a
return s.gu(s)},
gF(a){var s=this.a
return s.gF(s)},
gaf(){return this.a.gaf().ab(0,new A.iA(this),this.$ti.i("R<3,4>"))}}
A.iB.prototype={
$2(a,b){var s=this.a.$ti
this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("~(1,2)")}}
A.iA.prototype={
$1(a){var s=this.a.$ti
return new A.R(s.y[2].a(a.a),s.y[3].a(a.b),s.i("R<3,4>"))},
$S(){return this.a.$ti.i("R<3,4>(R<1,2>)")}}
A.bw.prototype={
j(a){return"LateInitializationError: "+this.a}}
A.bV.prototype={
gk(a){return this.a.length},
h(a,b){return this.a.charCodeAt(b)}}
A.nF.prototype={
$0(){return A.oB(null,t.H)},
$S:18}
A.kH.prototype={}
A.l.prototype={}
A.a4.prototype={
gq(a){var s=this
return new A.b1(s,s.gk(s),A.o(s).i("b1<a4.E>"))},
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
ab(a,b,c){return new A.aj(this,b,A.o(this).i("@<a4.E>").G(c).i("aj<1,2>"))},
a8(a,b){return A.dU(this,b,null,A.o(this).i("a4.E"))}}
A.dT.prototype={
ghL(){var s=J.aa(this.a),r=this.c
if(r==null||r>s)return s
return r},
gj4(){var s=J.aa(this.a),r=this.b
if(r>s)return s
return r},
gk(a){var s,r=J.aa(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
N(a,b){var s=this,r=s.gj4()+b
if(b<0||r>=s.ghL())throw A.a(A.fq(b,s.gk(0),s,null,"index"))
return J.hQ(s.a,r)},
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
A.ba.prototype={
gq(a){return new A.cD(J.ai(this.a),this.b,A.o(this).i("cD<1,2>"))},
gk(a){return J.aa(this.a)},
gu(a){return J.ou(this.a)},
gT(a){return this.b.$1(J.hR(this.a))},
N(a,b){return this.b.$1(J.hQ(this.a,b))}}
A.bY.prototype={$il:1}
A.cD.prototype={
m(){var s=this,r=s.b
if(r.m()){s.a=s.c.$1(r.gn())
return!0}s.a=null
return!1},
gn(){var s=this.a
return s==null?this.$ti.y[1].a(s):s}}
A.aj.prototype={
gk(a){return J.aa(this.a)},
N(a,b){return this.b.$1(J.hQ(this.a,b))}}
A.aU.prototype={
gq(a){return new A.h4(J.ai(this.a),this.b)},
ab(a,b,c){return new A.ba(this,b,this.$ti.i("@<1>").G(c).i("ba<1,2>"))}}
A.h4.prototype={
m(){var s,r
for(s=this.a,r=this.b;s.m();)if(r.$1(s.gn()))return!0
return!1},
gn(){return this.a.gn()}}
A.bi.prototype={
a8(a,b){A.i8(b,"count")
A.aF(b,"count")
return new A.bi(this.a,this.b+b,A.o(this).i("bi<1>"))},
gq(a){var s=this.a
return new A.fU(s.gq(s),this.b)}}
A.cv.prototype={
gk(a){var s=this.a,r=s.gk(s)-this.b
if(r>=0)return r
return 0},
a8(a,b){A.i8(b,"count")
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
gq(a){return new A.h5(J.ai(this.a),this.$ti.i("h5<1>"))}}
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
A.bq.prototype={$r:"+(1,2)",$s:1}
A.hq.prototype={$r:"+at,met(1,2)",$s:2}
A.br.prototype={$r:"+nodes,stop(1,2)",$s:4}
A.em.prototype={$r:"+data,event,timeStamp(1,2,3)",$s:5}
A.en.prototype={$r:"+queue,started,target,timer(1,2,3,4)",$s:7}
A.cu.prototype={
Y(a,b,c){var s=A.o(this)
return A.q3(this,s.c,s.y[1],b,c)},
gu(a){return this.gk(this)===0},
gF(a){return this.gk(this)!==0},
j(a){return A.oI(this)},
l(a,b,c){A.pN()},
C(a,b){A.pN()},
gaf(){return new A.cY(this.k_(),A.o(this).i("cY<R<1,2>>"))},
k_(){var s=this
return function(){var r=0,q=1,p=[],o,n,m
return function $async$gaf(a,b,c){if(b===1){p.push(c)
r=q}for(;;)switch(r){case 0:o=s.gL(),o=o.gq(o),n=A.o(s).i("R<1,2>")
case 2:if(!o.m()){r=3
break}m=o.gn()
r=4
return a.b=new A.R(m,s.h(0,m),n),1
case 4:r=2
break
case 3:return 0
case 1:return a.c=p.at(-1),3}}}},
$iz:1}
A.af.prototype={
gk(a){return this.b.length},
ge6(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
A(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
h(a,b){if(!this.A(b))return null
return this.b[this.a[b]]},
I(a,b){var s,r,q=this.ge6(),p=this.b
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
am(){var s=this,r=s.$map
if(r==null){r=new A.c5(s.$ti.i("c5<1,2>"))
A.rz(s.a,r)
s.$map=r}return r},
A(a){return this.am().A(a)},
h(a,b){return this.am().h(0,b)},
I(a,b){this.am().I(0,b)},
gL(){var s=this.am()
return new A.U(s,A.o(s).i("U<1>"))},
gad(){var s=this.am()
return new A.b9(s,A.o(s).i("b9<2>"))},
gk(a){return this.am().a}}
A.de.prototype={
v(a,b){A.tW()}}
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
am(){var s,r,q,p,o=this,n=o.$map
if(n==null){n=new A.c5(o.$ti.i("c5<1,1>"))
for(s=o.a,r=s.length,q=0;q<s.length;s.length===r||(0,A.M)(s),++q){p=s[q]
n.l(0,p,p)}o.$map=n}return n},
t(a,b){return this.am().A(b)}}
A.dQ.prototype={}
A.l_.prototype={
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
A.kj.prototype={
j(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.dk.prototype={}
A.ep.prototype={
j(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$iaR:1}
A.bU.prototype={
j(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.rM(r==null?"unknown":r)+"'"},
gJ(a){var s=A.pa(this)
return A.as(s==null?A.aW(this):s)},
gkY(){return this},
$C:"$1",
$R:1,
$D:null}
A.iF.prototype={$C:"$0",$R:0}
A.iG.prototype={$C:"$2",$R:2}
A.kS.prototype={}
A.kN.prototype={
j(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.rM(s)+"'"}}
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
gL(){return new A.U(this,A.o(this).i("U<1>"))},
gad(){return new A.b9(this,A.o(this).i("b9<2>"))},
gaf(){return new A.dy(this,A.o(this).i("dy<1,2>"))},
A(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.kf(a)},
kf(a){var s=this.d
if(s==null)return!1
return this.bj(s[this.bi(a)],a)>=0},
jy(a){return new A.U(this,A.o(this).i("U<1>")).cR(0,new A.jH(this,a))},
h(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.kg(b)},
kg(a){var s,r,q=this.d
if(q==null)return null
s=q[this.bi(a)]
r=this.bj(s,a)
if(r<0)return null
return s[r].b},
l(a,b,c){var s,r,q=this
if(typeof b=="string"){s=q.b
q.dB(s==null?q.b=q.cE():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=q.c
q.dB(r==null?q.c=q.cE():r,b,c)}else q.ki(b,c)},
ki(a,b){var s,r,q,p=this,o=p.d
if(o==null)o=p.d=p.cE()
s=p.bi(a)
r=o[s]
if(r==null)o[s]=[p.cF(a,b)]
else{q=p.bj(r,a)
if(q>=0)r[q].b=b
else r.push(p.cF(a,b))}},
aw(a,b){var s,r,q=this
if(q.A(a)){s=q.h(0,a)
return s==null?A.o(q).y[1].a(s):s}r=b.$0()
q.l(0,a,r)
return r},
C(a,b){var s=this
if(typeof b=="string")return s.eg(s.b,b)
else if(typeof b=="number"&&(b&0x3fffffff)===b)return s.eg(s.c,b)
else return s.kh(b)},
kh(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=o.bi(a)
r=n[s]
q=o.bj(r,a)
if(q<0)return null
p=r.splice(q,1)[0]
o.ev(p)
if(r.length===0)delete n[s]
return p.b},
K(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.cD()}},
I(a,b){var s=this,r=s.e,q=s.r
while(r!=null){b.$2(r.a,r.b)
if(q!==s.r)throw A.a(A.T(s))
r=r.c}},
dB(a,b,c){var s=a[b]
if(s==null)a[b]=this.cF(b,c)
else s.b=c},
eg(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.ev(s)
delete a[b]
return s.b},
cD(){this.r=this.r+1&1073741823},
cF(a,b){var s,r=this,q=new A.k1(a,b)
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.d=s
r.f=s.c=q}++r.a
r.cD()
return q},
ev(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.cD()},
bi(a){return J.av(a)&1073741823},
bj(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.k(a[r].a,b))return r
return-1},
j(a){return A.oI(this)},
cE(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s}}
A.jH.prototype={
$1(a){return J.k(this.a.h(0,a),this.b)},
$S(){return A.o(this.a).i("D(1)")}}
A.k1.prototype={}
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
A.b9.prototype={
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
bi(a){return A.x9(a)&1073741823},
bj(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.k(a[r].a,b))return r
return-1}}
A.ns.prototype={
$1(a){return this.a(a)},
$S:33}
A.nt.prototype={
$2(a,b){return this.a(a,b)},
$S:60}
A.nu.prototype={
$1(a){return this.a(a)},
$S:34}
A.cW.prototype={
gJ(a){return A.as(this.e_())},
e_(){return A.xj(this.$r,this.bD())},
j(a){return this.eu(!1)},
eu(a){var s,r,q,p,o,n=this.hS(),m=this.bD(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
o=m[q]
l=a?l+A.q9(o):l+A.d(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
hS(){var s,r=this.$s
while($.m8.length<=r)$.m8.push(null)
s=$.m8[r]
if(s==null){s=this.hx()
$.m8[r]=s}return s},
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
gB(a){return A.by(this.$s,this.a,this.b,B.i)}}
A.ho.prototype={
bD(){return[this.a,this.b,this.c]},
M(a,b){var s=this
if(b==null)return!1
return b instanceof A.ho&&s.$s===b.$s&&J.k(s.a,b.a)&&J.k(s.b,b.b)&&J.k(s.c,b.c)},
gB(a){var s=this
return A.by(s.$s,s.a,s.b,s.c)}}
A.hp.prototype={
bD(){return this.a},
M(a,b){if(b==null)return!1
return b instanceof A.hp&&this.$s===b.$s&&A.vl(this.a,b.a)},
gB(a){return A.by(this.$s,A.uD(this.a),B.i,B.i)}}
A.fu.prototype={
j(a){return"RegExp/"+this.a+"/"+this.b.flags},
gir(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.pZ(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
hy(){var s,r=this.a
if(!B.a.t(r,"("))return!1
s=this.b.unicode?"u":""
return new RegExp("(?:)|"+r,s).exec("").length>1},
eY(a){var s=this.b.exec(a)
if(s==null)return null
return new A.eh(s)},
cQ(a,b,c){var s=b.length
if(c>s)throw A.a(A.a5(c,0,s,null,null))
return new A.h6(this,b,c)},
eE(a,b){return this.cQ(0,b,0)},
hN(a,b){var s,r=this.gir()
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.eh(s)}}
A.eh.prototype={
gdr(){return this.b.index},
gcZ(){var s=this.b
return s.index+s[0].length},
$idF:1,
$ifQ:1}
A.h6.prototype={
gq(a){return new A.li(this.a,this.b,this.c)}}
A.li.prototype={
gn(){var s=this.d
return s==null?t.cz.a(s):s},
m(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.hN(l,s)
if(p!=null){m.d=p
o=p.gcZ()
if(p.b.index===o){s=!1
if(q.b.unicode){q=m.c
n=q+1
if(n<r){r=l.charCodeAt(q)
if(r>=55296&&r<=56319){s=l.charCodeAt(n)
s=s>=56320&&s<=57343}}}o=(s?o+1:o)+1}m.c=o
return!0}}m.b=m.d=null
return!1}}
A.dS.prototype={
gcZ(){return this.a+this.c.length},
$idF:1,
gdr(){return this.a}}
A.hw.prototype={
gq(a){return new A.me(this.a,this.b,this.c)},
gT(a){var s=this.b,r=this.a.indexOf(s,this.c)
if(r>=0)return new A.dS(r,s)
throw A.a(A.b0())}}
A.me.prototype={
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
A.lx.prototype={
ba(){var s=this.b
if(s===this)throw A.a(new A.bw("Local '"+this.a+"' has not been initialized."))
return s},
a9(){var s=this.b
if(s===this)throw A.a(A.oF(this.a))
return s},
sd0(a){var s=this
if(s.b!==s)throw A.a(new A.bw("Local '"+s.a+"' has already been initialized."))
s.b=a}}
A.cF.prototype={
gJ(a){return B.bS},
bQ(a,b,c){A.mG(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
eH(a){return this.bQ(a,0,null)},
bP(a,b,c){var s
A.mG(a,b,c)
s=new DataView(a,b)
return s},
eF(a){return this.bP(a,0,null)},
$iK:1,
$ib7:1}
A.cE.prototype={$icE:1}
A.dI.prototype={
gaD(a){if(((a.$flags|0)&2)!==0)return new A.hA(a.buffer)
else return a.buffer},
ia(a,b,c,d){var s=A.a5(b,0,c,d,null)
throw A.a(s)},
dG(a,b,c,d){if(b>>>0!==b||b>c)this.ia(a,b,c,d)}}
A.hA.prototype={
bQ(a,b,c){var s=A.uB(this.a,b,c)
s.$flags=3
return s},
eH(a){return this.bQ(0,0,null)},
bP(a,b,c){var s=A.ux(this.a,b,c)
s.$flags=3
return s},
eF(a){return this.bP(0,0,null)},
$ib7:1}
A.dG.prototype={
gJ(a){return B.bT},
$iK:1,
$ieX:1}
A.cG.prototype={
gk(a){return a.length},
j0(a,b,c,d,e){var s,r,q=a.length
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
h(a,b){A.bs(b,a,a.length)
return a[b]},
l(a,b,c){a.$flags&2&&A.a1(a)
A.bs(b,a,a.length)
a[b]=c},
U(a,b,c,d,e){a.$flags&2&&A.a1(a,5)
this.dt(a,b,c,d,e)},
b3(a,b,c,d){return this.U(a,b,c,d,0)},
$il:1,
$if:1,
$iv:1}
A.ay.prototype={
l(a,b,c){a.$flags&2&&A.a1(a)
A.bs(b,a,a.length)
a[b]=c},
U(a,b,c,d,e){a.$flags&2&&A.a1(a,5)
if(t.eB.b(d)){this.j0(a,b,c,d,e)
return}this.dt(a,b,c,d,e)},
b3(a,b,c,d){return this.U(a,b,c,d,0)},
$il:1,
$if:1,
$iv:1}
A.fB.prototype={
gJ(a){return B.bU},
$iK:1,
$ijl:1}
A.fC.prototype={
gJ(a){return B.bV},
$iK:1,
$ijm:1}
A.fD.prototype={
gJ(a){return B.bW},
h(a,b){A.bs(b,a,a.length)
return a[b]},
$iK:1,
$ijB:1}
A.fE.prototype={
gJ(a){return B.bX},
h(a,b){A.bs(b,a,a.length)
return a[b]},
$iK:1,
$ijC:1}
A.fF.prototype={
gJ(a){return B.bY},
h(a,b){A.bs(b,a,a.length)
return a[b]},
$iK:1,
$ijD:1}
A.dJ.prototype={
gJ(a){return B.c0},
h(a,b){A.bs(b,a,a.length)
return a[b]},
$iK:1,
$il1:1}
A.fG.prototype={
gJ(a){return B.c1},
h(a,b){A.bs(b,a,a.length)
return a[b]},
$iK:1,
$il2:1}
A.dK.prototype={
gJ(a){return B.c2},
gk(a){return a.length},
h(a,b){A.bs(b,a,a.length)
return a[b]},
$iK:1,
$il3:1}
A.bc.prototype={
gJ(a){return B.c3},
gk(a){return a.length},
h(a,b){A.bs(b,a,a.length)
return a[b]},
b5(a,b,c){return new Uint8Array(a.subarray(b,A.w7(b,c,a.length)))},
$iK:1,
$ibc:1,
$il4:1}
A.ei.prototype={}
A.ej.prototype={}
A.ek.prototype={}
A.el.prototype={}
A.aQ.prototype={
i(a){return A.eA(v.typeUniverse,this,a)},
G(a){return A.qM(v.typeUniverse,this,a)}}
A.he.prototype={}
A.ev.prototype={
j(a){return A.aB(this.a,null)},
$iqp:1}
A.hd.prototype={
j(a){return this.a}}
A.ew.prototype={$ibl:1}
A.mg.prototype={
fk(){var s=this.c
this.c=s+1
return this.a.charCodeAt(s)-$.tk()},
kI(){var s=this.c
this.c=s+1
return this.a.charCodeAt(s)},
kH(){var s=A.al(this.kI())
if(s===$.tr())return"Dead"
else return s}}
A.mh.prototype={
$1(a){return new A.R(a.b.charCodeAt(0),a.a,t.a9)},
$S:62}
A.dC.prototype={
fL(a,b,c){var s,r,q,p=this.a.h(0,a),o=p==null?null:p.h(0,b)
if(o===255)return c
if(o==null){p=a==null
if((p?"":a).length===0)s=(b==null?"":b).length===0
else s=!1
if(s)return null
p=p?"":a
r=A.xp(p,b==null?"":b)
if(r!=null)return r
q=A.w6(b)
if(q!=null)return q}return o}}
A.lk.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:10}
A.lj.prototype={
$1(a){var s,r
this.a.a=a
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:64}
A.ll.prototype={
$0(){this.a.$0()},
$S:19}
A.lm.prototype={
$0(){this.a.$0()},
$S:19}
A.eu.prototype={
hb(a,b){if(self.setTimeout!=null)this.b=self.setTimeout(A.d4(new A.ml(this,b),0),a)
else throw A.a(A.V("`setTimeout()` not found."))},
hc(a,b){if(self.setTimeout!=null)this.b=self.setInterval(A.d4(new A.mk(this,a,Date.now(),b),0),a)
else throw A.a(A.V("Periodic timer."))},
a2(){if(self.setTimeout!=null){var s=this.b
if(s==null)return
if(this.a)self.clearTimeout(s)
else self.clearInterval(s)
this.b=null}else throw A.a(A.V("Canceling a timer."))},
$ikZ:1}
A.ml.prototype={
$0(){var s=this.a
s.b=null
s.c=1
this.b.$0()},
$S:0}
A.mk.prototype={
$0(){var s,r=this,q=r.a,p=q.c+1,o=r.b
if(o>0){s=Date.now()-r.c
if(s>(p+1)*o)p=B.b.h3(s,o)}q.c=p
r.d.$1(q)},
$S:19}
A.e_.prototype={
aE(a){var s,r=this
if(a==null)a=r.$ti.c.a(a)
if(!r.b)r.a.aB(a)
else{s=r.a
if(r.$ti.i("G<1>").b(a))s.dF(a)
else s.bA(a)}},
bS(){return this.aE(null)},
cT(a,b){var s=this.a
if(this.b)s.aC(new A.ae(a,b))
else s.bx(new A.ae(a,b))},
$if2:1}
A.my.prototype={
$1(a){return this.a.$2(0,a)},
$S:20}
A.mz.prototype={
$2(a,b){this.a.$2(1,new A.dk(a,b))},
$S:67}
A.nd.prototype={
$2(a,b){this.a(a,b)},
$S:68}
A.hy.prototype={
gn(){return this.b},
iW(a,b){var s,r,q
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
o.d=null}q=o.iW(m,n)
if(1===q)return!0
if(0===q){o.b=null
p=o.e
if(p==null||p.length===0){o.a=A.qH
return!1}o.a=p.pop()
m=0
n=null
continue}if(2===q){m=0
n=null
continue}if(3===q){n=o.c
o.c=null
p=o.e
if(p==null||p.length===0){o.b=null
o.a=A.qH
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
return 2}else{q.d=J.ai(a)
return 2}}}
A.cY.prototype={
gq(a){return new A.hy(this.a())}}
A.ae.prototype={
j(a){return A.d(this.a)},
$iJ:1,
gb4(){return this.b}}
A.P.prototype={}
A.cR.prototype={
cG(){},
cH(){}}
A.cd.prototype={
gb9(){return this.c<4},
eh(a){var s=a.CW,r=a.ch
if(s==null)this.d=r
else s.ch=r
if(r==null)this.e=s
else r.CW=s
a.CW=a
a.ch=a},
j6(a,b,c,d){var s,r,q,p,o,n,m=this
if((m.c&4)!==0){s=new A.cT($.x)
A.rK(s.giw())
if(c!=null)s.c=c
return s}s=$.x
r=d?1:0
q=b!=null?32:0
A.v9(s,b)
p=c==null?A.x5():c
o=new A.cR(m,a,p,s,r|q,A.o(m).i("cR<1>"))
o.CW=o
o.ch=o
o.ay=m.c&1
n=m.e
m.e=o
o.ch=null
o.CW=n
if(n==null)m.d=o
else n.ch=o
if(m.d===o)A.ro(m.a)
return o},
iO(a){var s,r=this
A.o(r).i("cR<1>").a(a)
if(a.ch===a)return null
s=a.ay
if((s&2)!==0)a.ay=s|4
else{r.eh(a)
if((r.c&2)===0&&r.d==null)r.ck()}return null},
b6(){if((this.c&4)!==0)return new A.bj("Cannot add new events after calling close")
return new A.bj("Cannot add new events while doing an addStream")},
v(a,b){if(!this.gb9())throw A.a(this.b6())
this.aR(b)},
D(){var s,r,q=this
if((q.c&4)!==0){s=q.r
s.toString
return s}if(!q.gb9())throw A.a(q.b6())
q.c|=4
r=q.r
if(r==null)r=q.r=new A.C($.x,t.D)
q.bc()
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
if(p.d==null)p.ck()},
ck(){if((this.c&4)!==0){var s=this.r
if((s.a&30)===0)s.aB(null)}A.ro(this.b)}}
A.et.prototype={
gb9(){return A.cd.prototype.gb9.call(this)&&(this.c&2)===0},
b6(){if((this.c&2)!==0)return new A.bj(u.o)
return this.h1()},
aR(a){var s=this,r=s.d
if(r==null)return
if(r===s.e){s.c|=2
r.dz(a)
s.c&=4294967293
if(s.d==null)s.ck()
return}s.dW(new A.mi(s,a))},
bc(){var s=this
if(s.d!=null)s.dW(new A.mj(s))
else s.r.aB(null)}}
A.mi.prototype={
$1(a){a.dz(this.b)},
$S(){return this.a.$ti.i("~(bn<1>)")}}
A.mj.prototype={
$1(a){a.hs()},
$S(){return this.a.$ti.i("~(bn<1>)")}}
A.e0.prototype={
aR(a){var s
for(s=this.d;s!=null;s=s.ch)s.bw(new A.e8(a))},
bc(){var s=this.d
if(s!=null)for(;s!=null;s=s.ch)s.bw(B.U)
else this.r.aB(null)}}
A.js.prototype={
$0(){this.c.a(null)
this.b.dK(null)},
$S:0}
A.jv.prototype={
$2(a,b){var s=this,r=s.a,q=--r.b
if(r.a!=null){r.a=null
r.d=a
r.c=b
if(q===0||s.c)s.d.aC(new A.ae(a,b))}else if(q===0&&!s.c){q=r.d
q.toString
r=r.c
r.toString
s.d.aC(new A.ae(q,r))}},
$S:17}
A.ju.prototype={
$1(a){var s,r,q,p,o,n,m=this,l=m.a,k=--l.b,j=l.a
if(j!=null){J.d9(j,m.b,a)
if(J.k(k,0)){l=m.d
s=A.c([],l.i("m<0>"))
for(q=j,p=q.length,o=0;o<q.length;q.length===p||(0,A.M)(q),++o){r=q[o]
n=r
if(n==null)n=l.a(n)
J.eR(s,n)}m.c.bA(s)}}else if(J.k(k,0)&&!m.f){s=l.d
s.toString
l=l.c
l.toString
m.c.aC(new A.ae(s,l))}},
$S(){return this.d.i("E(0)")}}
A.e5.prototype={
cT(a,b){var s=this.a
if((s.a&30)!==0)throw A.a(A.az("Future already completed"))
s.bx(A.wp(a,b))},
bg(a){return this.cT(a,null)},
$if2:1}
A.aA.prototype={
aE(a){var s=this.a
if((s.a&30)!==0)throw A.a(A.az("Future already completed"))
s.aB(a)},
bS(){return this.aE(null)}}
A.bG.prototype={
kq(a){if((this.c&15)!==6)return!0
return this.b.b.c8(this.d,a.a)},
kc(a){var s,r=this.e,q=null,p=a.a,o=this.b.b
if(t.W.b(r))q=o.fp(r,p,a.b)
else q=o.c8(r,p)
try{p=q
return p}catch(s){if(t.eK.b(A.Q(s))){if((this.c&1)!==0)throw A.a(A.aw("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.a(A.aw("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.C.prototype={
bp(a,b,c){var s,r,q=$.x
if(q===B.h){if(b!=null&&!t.W.b(b)&&!t.bI.b(b))throw A.a(A.cq(b,"onError",u.c))}else if(b!=null)b=A.rj(b,q)
s=new A.C(q,c.i("C<0>"))
r=b==null?1:3
this.bv(new A.bG(s,r,a,b,this.$ti.i("@<1>").G(c).i("bG<1,2>")))
return s},
ai(a,b){return this.bp(a,null,b)},
es(a,b,c){var s=new A.C($.x,c.i("C<0>"))
this.bv(new A.bG(s,19,a,b,this.$ti.i("@<1>").G(c).i("bG<1,2>")))
return s},
bR(a){var s=this.$ti,r=$.x,q=new A.C(r,s)
if(r!==B.h)a=A.rj(a,r)
this.bv(new A.bG(q,2,null,a,s.i("bG<1,1>")))
return q},
j_(a){this.a=this.a&1|16
this.c=a},
by(a){this.a=a.a&30|this.a&1
this.c=a.c},
bv(a){var s=this,r=s.a
if(r<=3){a.a=s.c
s.c=a}else{if((r&4)!==0){r=s.c
if((r.a&24)===0){r.bv(a)
return}s.by(r)}A.d1(null,null,s.b,new A.lD(s,a))}},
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
return}n.by(s)}m.a=n.bK(a)
A.d1(null,null,n.b,new A.lH(m,n))}},
bb(){var s=this.c
this.c=null
return this.bK(s)},
bK(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
dK(a){var s=this,r=s.bb()
s.a=8
s.c=a
A.cg(s,r)},
bA(a){var s=this,r=s.bb()
s.a=8
s.c=a
A.cg(s,r)},
hw(a){var s,r,q=this
if((a.a&16)!==0){s=q.b===a.b
s=!(s||s)}else s=!1
if(s)return
r=q.bb()
q.by(a)
A.cg(q,r)},
aC(a){var s=this.bb()
this.j_(a)
A.cg(this,s)},
hv(a,b){this.aC(new A.ae(a,b))},
aB(a){if(this.$ti.i("G<1>").b(a)){this.dF(a)
return}this.ho(a)},
ho(a){this.a^=2
A.d1(null,null,this.b,new A.lF(this,a))},
dF(a){A.oT(a,this,!1)
return},
bx(a){this.a^=2
A.d1(null,null,this.b,new A.lE(this,a))},
$iG:1}
A.lD.prototype={
$0(){A.cg(this.a,this.b)},
$S:0}
A.lH.prototype={
$0(){A.cg(this.b,this.a.a)},
$S:0}
A.lG.prototype={
$0(){A.oT(this.a.a,this.b,!0)},
$S:0}
A.lF.prototype={
$0(){this.a.bA(this.b)},
$S:0}
A.lE.prototype={
$0(){this.a.aC(this.b)},
$S:0}
A.lK.prototype={
$0(){var s,r,q,p,o,n,m,l,k=this,j=null
try{q=k.a.a
j=q.b.b.bo(q.d)}catch(p){s=A.Q(p)
r=A.aL(p)
if(k.c&&k.b.a.c.a===s){q=k.a
q.c=k.b.a.c}else{q=s
o=r
if(o==null)o=A.ia(q)
n=k.a
n.c=new A.ae(q,o)
q=n}q.b=!0
return}if(j instanceof A.C&&(j.a&24)!==0){if((j.a&16)!==0){q=k.a
q.c=j.c
q.b=!0}return}if(j instanceof A.C){m=k.b.a
l=new A.C(m.b,m.$ti)
j.bp(new A.lL(l,m),new A.lM(l),t.H)
q=k.a
q.c=l
q.b=!1}},
$S:0}
A.lL.prototype={
$1(a){this.a.hw(this.b)},
$S:10}
A.lM.prototype={
$2(a,b){this.a.aC(new A.ae(a,b))},
$S:27}
A.lJ.prototype={
$0(){var s,r,q,p,o,n
try{q=this.a
p=q.a
q.c=p.b.b.c8(p.d,this.b)}catch(o){s=A.Q(o)
r=A.aL(o)
q=s
p=r
if(p==null)p=A.ia(q)
n=this.a
n.c=new A.ae(q,p)
n.b=!0}},
$S:0}
A.lI.prototype={
$0(){var s,r,q,p,o,n,m,l=this
try{s=l.a.a.c
p=l.b
if(p.a.kq(s)&&p.a.e!=null){p.c=p.a.kc(s)
p.b=!1}}catch(o){r=A.Q(o)
q=A.aL(o)
p=l.a.a.c
if(p.a===r){n=l.b
n.c=p
p=n}else{p=r
n=q
if(n==null)n=A.ia(p)
m=l.b
m.c=new A.ae(p,n)
p=m}p.b=!0}},
$S:0}
A.h7.prototype={}
A.cM.prototype={
gk(a){var s={},r=new A.C($.x,t.fJ)
s.a=0
this.f9(new A.kO(s,this),!0,new A.kP(s,r),r.ghu())
return r}}
A.kO.prototype={
$1(a){++this.a.a},
$S(){return A.o(this.b).i("~(1)")}}
A.kP.prototype={
$0(){this.b.dK(this.a.a)},
$S:0}
A.e6.prototype={
gB(a){return(A.cJ(this.a)^892482866)>>>0},
M(a,b){if(b==null)return!1
if(this===b)return!0
return b instanceof A.P&&b.a===this.a}}
A.e7.prototype={
e9(){return this.w.iO(this)},
cG(){},
cH(){}}
A.bn.prototype={
a2(){if(((this.e&=4294967279)&8)===0)this.dE()
var s=$.pk()
return s},
dE(){var s,r=this,q=r.e|=8
if((q&128)!==0){s=r.r
if(s.a===1)s.a=3}if((q&64)===0)r.r=null
r.f=r.e9()},
dz(a){var s=this.e
if((s&8)!==0)return
if(s<64)this.aR(a)
else this.bw(new A.e8(a))},
hs(){var s=this,r=s.e
if((r&8)!==0)return
r|=2
s.e=r
if(r<64)s.bc()
else s.bw(B.U)},
cG(){},
cH(){},
e9(){return null},
bw(a){var s,r,q=this,p=q.r
if(p==null)p=q.r=new A.hm()
s=p.c
if(s==null)p.b=p.c=a
else{s.sbl(a)
p.c=a}r=q.e
if((r&128)===0){r|=128
q.e=r
if(r<256)p.dk(q)}},
aR(a){var s=this,r=s.e
s.e=r|64
s.d.dc(s.a,a)
s.e&=4294967231
s.hr((r&4)!==0)},
bc(){this.dE()
this.e|=16
new A.lu(this).$0()},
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
if(r)q.cG()
else q.cH()
p=q.e&=4294967231}if((p&128)!==0&&p<256)q.r.dk(q)},
$ibC:1}
A.lu.prototype={
$0(){var s=this.a,r=s.e
if((r&16)===0)return
s.e=r|74
s.d.c7(s.c)
s.e&=4294967231},
$S:0}
A.er.prototype={
f9(a,b,c,d){return this.a.j6(a,d,c,b===!0)},
a5(a){return this.f9(a,null,null,null)}}
A.hb.prototype={
gbl(){return this.a},
sbl(a){return this.a=a}}
A.e8.prototype={
fg(a){a.aR(this.b)}}
A.lz.prototype={
fg(a){a.bc()},
gbl(){return null},
sbl(a){throw A.a(A.az("No events after a done."))}}
A.hm.prototype={
dk(a){var s=this,r=s.a
if(r===1)return
if(r>=1){s.a=1
return}A.rK(new A.lY(s,a))
s.a=1}}
A.lY.prototype={
$0(){var s,r,q=this.a,p=q.a
q.a=0
if(p===3)return
s=q.b
r=s.gbl()
q.b=r
if(r==null)q.c=null
s.fg(this.b)},
$S:0}
A.cT.prototype={
a2(){this.a=-1
this.c=null
return $.pk()},
ix(){var s,r=this,q=r.a-1
if(q===0){r.a=-1
s=r.c
if(s!=null){r.c=null
r.b.c7(s)}}else r.a=q},
$ibC:1}
A.hv.prototype={}
A.mv.prototype={}
A.m9.prototype={
c7(a){var s,r,q
try{if(B.h===$.x){a.$0()
return}A.rl(null,null,this,a)}catch(q){s=A.Q(q)
r=A.aL(q)
A.hK(s,r)}},
kS(a,b){var s,r,q
try{if(B.h===$.x){a.$1(b)
return}A.rm(null,null,this,a,b)}catch(q){s=A.Q(q)
r=A.aL(q)
A.hK(s,r)}},
dc(a,b){return this.kS(a,b,t.z)},
eJ(a,b,c){return new A.md(this,a,c,b)},
jv(a,b,c,d){return new A.ma(this,a,c,d,b)},
cS(a){return new A.mb(this,a)},
eK(a,b){return new A.mc(this,a,b)},
kP(a){if($.x===B.h)return a.$0()
return A.rl(null,null,this,a)},
bo(a){return this.kP(a,t.z)},
kR(a,b){if($.x===B.h)return a.$1(b)
return A.rm(null,null,this,a,b)},
c8(a,b){var s=t.z
return this.kR(a,b,s,s)},
kQ(a,b,c){if($.x===B.h)return a.$2(b,c)
return A.wL(null,null,this,a,b,c)},
fp(a,b,c){var s=t.z
return this.kQ(a,b,c,s,s,s)},
kK(a){return a},
da(a){var s=t.z
return this.kK(a,s,s,s)}}
A.md.prototype={
$1(a){return this.a.c8(this.b,a)},
$S(){return this.d.i("@<0>").G(this.c).i("1(2)")}}
A.ma.prototype={
$2(a,b){return this.a.fp(this.b,a,b)},
$S(){return this.e.i("@<0>").G(this.c).G(this.d).i("1(2,3)")}}
A.mb.prototype={
$0(){return this.a.c7(this.b)},
$S:0}
A.mc.prototype={
$1(a){return this.a.dc(this.b,a)},
$S(){return this.c.i("~(0)")}}
A.n9.prototype={
$0(){A.u9(this.a,this.b)},
$S:0}
A.ed.prototype={
gk(a){return this.a},
gu(a){return this.a===0},
gF(a){return this.a!==0},
gL(){return new A.ch(this,this.$ti.i("ch<1>"))},
gad(){var s=this.$ti
return A.k7(new A.ch(this,s.i("ch<1>")),new A.lP(this),s.c,s.y[1])},
A(a){var s,r
if(typeof a=="string"&&a!=="__proto__"){s=this.b
return s==null?!1:s[a]!=null}else if(typeof a=="number"&&(a&1073741823)===a){r=this.c
return r==null?!1:r[a]!=null}else return this.hC(a)},
hC(a){var s=this.d
if(s==null)return!1
return this.al(this.dY(s,a),a)>=0},
h(a,b){var s,r,q
if(typeof b=="string"&&b!=="__proto__"){s=this.b
r=s==null?null:A.oU(s,b)
return r}else if(typeof b=="number"&&(b&1073741823)===b){q=this.c
r=q==null?null:A.oU(q,b)
return r}else return this.hZ(b)},
hZ(a){var s,r,q=this.d
if(q==null)return null
s=this.dY(q,a)
r=this.al(s,a)
return r<0?null:s[r+1]},
l(a,b,c){var s,r,q,p,o,n,m=this
if(typeof b=="string"&&b!=="__proto__"){s=m.b
m.dI(s==null?m.b=A.oV():s,b,c)}else if(typeof b=="number"&&(b&1073741823)===b){r=m.c
m.dI(r==null?m.c=A.oV():r,b,c)}else{q=m.d
if(q==null)q=m.d=A.oV()
p=A.eN(b)&1073741823
o=q[p]
if(o==null){A.oW(q,p,[b,c]);++m.a
m.e=null}else{n=m.al(o,b)
if(n>=0)o[n+1]=c
else{o.push(b,c);++m.a
m.e=null}}}},
C(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.b7(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.b7(s.c,b)
else return s.cK(b)},
cK(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=A.eN(a)&1073741823
r=n[s]
q=o.al(r,a)
if(q<0)return null;--o.a
o.e=null
p=r.splice(q,2)[1]
if(0===r.length)delete n[s]
return p},
I(a,b){var s,r,q,p,o,n=this,m=n.dL()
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
A.lP.prototype={
$1(a){var s=this.a,r=s.h(0,a)
return r==null?s.$ti.y[1].a(r):r},
$S(){return this.a.$ti.i("2(1)")}}
A.ee.prototype={
al(a,b){var s,r,q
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
gq(a){var s=this,r=new A.cU(s,s.r,A.o(s).i("cU<1>"))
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
return this.al(s[this.cp(a)],a)>=0},
gT(a){var s=this.e
if(s==null)throw A.a(A.az("No elements"))
return s.a},
v(a,b){var s,r,q=this
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.dH(s==null?q.b=A.oX():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.dH(r==null?q.c=A.oX():r,b)}else return q.bz(b)},
bz(a){var s,r,q=this,p=q.d
if(p==null)p=q.d=A.oX()
s=q.cp(a)
r=p[s]
if(r==null)p[s]=[q.co(a)]
else{if(q.al(r,a)>=0)return!1
r.push(q.co(a))}return!0},
C(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.b7(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.b7(s.c,b)
else return s.cK(b)},
cK(a){var s,r,q,p,o=this,n=o.d
if(n==null)return!1
s=o.cp(a)
r=n[s]
q=o.al(r,a)
if(q<0)return!1
p=r.splice(q,1)[0]
if(0===r.length)delete n[s]
o.dJ(p)
return!0},
dH(a,b){if(a[b]!=null)return!1
a[b]=this.co(b)
return!0},
b7(a,b){var s
if(a==null)return!1
s=a[b]
if(s==null)return!1
this.dJ(s)
delete a[b]
return!0},
cn(){this.r=this.r+1&1073741823},
co(a){var s,r=this,q=new A.lX(a)
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.c=s
r.f=s.b=q}++r.a
r.cn()
return q},
dJ(a){var s=this,r=a.c,q=a.b
if(r==null)s.e=q
else r.b=q
if(q==null)s.f=r
else q.c=r;--s.a
s.cn()},
cp(a){return J.av(a)&1073741823},
al(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.k(a[r].a,b))return r
return-1}}
A.lX.prototype={}
A.cU.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.a(A.T(q))
else if(r==null){s.d=null
return!1}else{s.d=r.a
s.c=r.b
return!0}}}
A.k2.prototype={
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
d_(a,b){var s,r=this.gk(a)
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
a6(a,b){this.hT(a,b,!1)},
hT(a,b,c){var s,r,q=this,p=A.c([],A.aW(a).i("m<y.E>")),o=q.gk(a)
for(s=0;s<o;++s){r=q.h(a,s)
if(J.k(b.$1(r),!1))p.push(r)
if(o!==q.gk(a))throw A.a(A.T(a))}if(p.length!==q.gk(a)){q.b3(a,0,p.length,p)
q.sk(a,p.length)}},
b1(a,b,c){A.bf(b,c,this.gk(a))
if(c>b)this.ht(a,b,c)},
k6(a,b,c,d){var s
A.bf(b,c,this.gk(a))
for(s=b;s<c;++s)this.l(a,s,d)},
U(a,b,c,d,e){var s,r,q,p
A.bf(b,c,this.gk(a))
s=c-b
if(s===0)return
A.aF(e,"skipCount")
if(t.j.b(d)){r=e
q=d}else{q=J.hT(d,e).de(0,!1)
r=0}if(r+s>q.length)throw A.a(A.pW())
if(r<b)for(p=s-1;p>=0;--p)this.l(a,b+p,q[r+p])
else for(p=0;p<s;++p)this.l(a,b+p,q[r+p])},
b3(a,b,c,d){return this.U(a,b,c,d,0)},
j(a){return A.fr(a,"[","]")},
$il:1,
$if:1,
$iv:1}
A.F.prototype={
Y(a,b,c){var s=A.o(this)
return A.q3(this,s.i("F.K"),s.i("F.V"),b,c)},
I(a,b){var s,r,q,p
for(s=this.gL(),s=s.gq(s),r=A.o(this).i("F.V");s.m();){q=s.gn()
p=this.h(0,q)
b.$2(q,p==null?r.a(p):p)}},
gaf(){return this.gL().ab(0,new A.k5(this),A.o(this).i("R<F.K,F.V>"))},
jn(a){var s,r,q
for(s=A.o(a),r=new A.cD(J.ai(a.a),a.b,s.i("cD<1,2>")),s=s.y[1];r.m();){q=r.a
if(q==null)q=s.a(q)
this.l(0,q.a,q.b)}},
a6(a,b){var s,r,q,p,o=this,n=A.o(o),m=A.c([],n.i("m<F.K>"))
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
gad(){return new A.eg(this,A.o(this).i("eg<F.K,F.V>"))},
j(a){return A.oI(this)},
$iz:1}
A.k5.prototype={
$1(a){var s=this.a,r=s.h(0,a)
if(r==null)r=A.o(s).i("F.V").a(r)
return new A.R(a,r,A.o(s).i("R<F.K,F.V>"))},
$S(){return A.o(this.a).i("R<F.K,F.V>(F.K)")}}
A.k6.prototype={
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
A.hz.prototype={
l(a,b,c){throw A.a(A.V("Cannot modify unmodifiable map"))}}
A.dE.prototype={
Y(a,b,c){return this.a.Y(0,b,c)},
h(a,b){return this.a.h(0,b)},
l(a,b,c){this.a.l(0,b,c)},
A(a){return this.a.A(a)},
I(a,b){this.a.I(0,b)},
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
A.bE.prototype={
Y(a,b,c){return new A.bE(this.a.Y(0,b,c),b.i("@<0>").G(c).i("bE<1,2>"))}}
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
fm(){var s,r,q=this,p=q.b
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
A.bg.prototype={
gu(a){return this.gk(this)===0},
gF(a){return this.gk(this)!==0},
aS(a,b){var s
for(s=b.a,s=new A.cA(s,s.r,s.e);s.m();)this.v(0,s.d)},
ab(a,b,c){return new A.bY(this,b,A.o(this).i("@<1>").G(c).i("bY<1,2>"))},
j(a){return A.fr(this,"{","}")},
d_(a,b){var s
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
a8(a,b){return A.qe(this,b,A.o(this).c)},
gT(a){var s=this.gq(this)
if(!s.m())throw A.a(A.b0())
return s.gn()},
N(a,b){var s,r
A.aF(b,"index")
s=this.gq(this)
for(r=b;s.m();){if(r===0)return s.gn();--r}throw A.a(A.fq(b,b-r,this,null,"index"))},
$il:1,
$if:1,
$ibB:1}
A.eo.prototype={}
A.eB.prototype={}
A.hi.prototype={
h(a,b){var s,r=this.b
if(r==null)return this.c.h(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.iJ(b):s}},
gk(a){return this.b==null?this.c.a:this.aL().length},
gu(a){return this.gk(0)===0},
gF(a){return this.gk(0)>0},
gL(){if(this.b==null){var s=this.c
return new A.U(s,A.o(s).i("U<1>"))}return new A.hj(this)},
gad(){var s,r=this
if(r.b==null){s=r.c
return new A.b9(s,A.o(s).i("b9<2>"))}return A.k7(r.aL(),new A.lT(r),t.N,t.z)},
l(a,b,c){var s,r,q=this
if(q.b==null)q.c.l(0,b,c)
else if(q.A(b)){s=q.b
s[b]=c
r=q.a
if(r==null?s!=null:r!==s)r[b]=null}else q.ew().l(0,b,c)},
A(a){if(this.b==null)return this.c.A(a)
if(typeof a!="string")return!1
return Object.prototype.hasOwnProperty.call(this.a,a)},
C(a,b){if(this.b!=null&&!this.A(b))return null
return this.ew().C(0,b)},
I(a,b){var s,r,q,p,o=this
if(o.b==null)return o.c.I(0,b)
s=o.aL()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.mH(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.a(A.T(o))}},
aL(){var s=this.c
if(s==null)s=this.c=A.c(Object.keys(this.a),t.s)
return s},
ew(){var s,r,q,p,o,n=this
if(n.b==null)return n.c
s=A.j(t.N,t.z)
r=n.aL()
for(q=0;p=r.length,q<p;++q){o=r[q]
s.l(0,o,n.h(0,o))}if(p===0)r.push("")
else B.c.K(r)
n.a=n.b=null
return n.c=s},
iJ(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.mH(this.a[a])
return this.b[a]=s}}
A.lT.prototype={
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
s.v(0,A.rh(r.charCodeAt(0)==0?r:r,q.b))
s.D()}}
A.mq.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:true})
return s}catch(r){}return null},
$S:36}
A.mp.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:false})
return s}catch(r){}return null},
$S:36}
A.id.prototype={
ks(a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a="Invalid base64 encoding length "
a2=A.bf(a1,a2,a0.length)
s=$.t6()
for(r=a1,q=r,p=null,o=-1,n=-1,m=0;r<a2;r=l){l=r+1
k=a0.charCodeAt(r)
if(k===37){j=l+2
if(j<=a2){i=A.nr(a0.charCodeAt(l))
h=A.nr(a0.charCodeAt(l+1))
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
A.ie.prototype={
ak(a){return new A.mo(new A.hC(new A.eE(!1),a,a.a),new A.ln(u.n))}}
A.ln.prototype={
jH(a){return new Uint8Array(a)},
jW(a,b,c,d){var s,r=this,q=(r.a&3)+(c-b),p=B.b.V(q,3),o=p*4
if(d&&q-p*3>0)o+=4
s=r.jH(o)
r.a=A.v8(r.b,a,b,c,d,s,0,r.a)
if(o>0)return s
return null}}
A.lo.prototype={
v(a,b){this.dN(b,0,b.length,!1)},
D(){this.dN(B.bm,0,0,!0)}}
A.mo.prototype={
dN(a,b,c,d){var s=this.b.jW(a,b,c,d)
if(s!=null)this.a.aT(s,0,s.length,d)}}
A.it.prototype={}
A.lv.prototype={
v(a,b){this.a.a.a+=b},
D(){this.a.D()}}
A.eZ.prototype={}
A.hs.prototype={
v(a,b){this.b.push(b)},
D(){this.a.$1(this.b)}}
A.f1.prototype={}
A.df.prototype={
kb(a){return new A.hf(this,a)},
ak(a){throw A.a(A.V("This converter does not support chunked conversions: "+this.j(0)))}}
A.hf.prototype={
ak(a){return this.a.ak(new A.ef(this.b.a,a,new A.a_("")))}}
A.j8.prototype={}
A.dw.prototype={
j(a){var s=A.fh(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+s}}
A.fw.prototype={
j(a){return"Cyclic error in JSON stringify"}}
A.jI.prototype={
X(a,b){var s=A.rh(a,this.gjM().a)
return s},
aF(a){return this.X(a,null)},
aq(a,b){var s=A.ve(a,this.gjY().b,null)
return s},
jV(a){return this.aq(a,null)},
gjY(){return B.aK},
gjM(){return B.a_}}
A.jK.prototype={
ak(a){return new A.lS(null,this.b,a)}}
A.lS.prototype={
v(a,b){var s,r=this
if(r.d)throw A.a(A.az("Only one call to add allowed"))
r.d=!0
s=r.c.eG()
A.qz(b,s,r.b,r.a)
s.D()},
D(){}}
A.jJ.prototype={
ak(a){return new A.ef(this.a,a,new A.a_(""))}}
A.lV.prototype={
fA(a){var s,r,q,p,o,n=this,m=a.length
for(s=0,r=0;r<m;++r){q=a.charCodeAt(r)
if(q>92){if(q>=55296){p=q&64512
if(p===55296){o=r+1
o=!(o<m&&(a.charCodeAt(o)&64512)===56320)}else o=!1
if(!o)if(p===56320){p=r-1
p=!(p>=0&&(a.charCodeAt(p)&64512)===55296)}else p=!1
else p=!0
if(p){if(r>s)n.cd(a,s,r)
s=r+1
n.H(92)
n.H(117)
n.H(100)
p=q>>>8&15
n.H(p<10?48+p:87+p)
p=q>>>4&15
n.H(p<10?48+p:87+p)
p=q&15
n.H(p<10?48+p:87+p)}}continue}if(q<32){if(r>s)n.cd(a,s,r)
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
break}}else if(q===34||q===92){if(r>s)n.cd(a,s,r)
s=r+1
n.H(92)
n.H(q)}}if(s===0)n.a1(a)
else if(s<m)n.cd(a,s,m)},
cm(a){var s,r,q,p
for(s=this.a,r=s.length,q=0;q<r;++q){p=s[q]
if(a==null?p==null:a===p)throw A.a(new A.fw(a,null))}s.push(a)},
cc(a){var s,r,q,p,o=this
if(o.fz(a))return
o.cm(a)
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
return!0}else if(t.j.b(a)){r.cm(a)
r.kV(a)
r.a.pop()
return!0}else if(t.f.b(a)){r.cm(a)
s=r.kW(a)
r.a.pop()
return s}else return!1},
kV(a){var s,r,q=this
q.a1("[")
s=J.at(a)
if(s.gF(a)){q.cc(s.h(a,0))
for(r=1;r<s.gk(a);++r){q.a1(",")
q.cc(s.h(a,r))}}q.a1("]")},
kW(a){var s,r,q,p,o=this,n={}
if(a.gu(a)){o.a1("{}")
return!0}s=a.gk(a)*2
r=A.c6(s,null,!1,t.X)
q=n.a=0
n.b=!0
a.I(0,new A.lW(n,r))
if(!n.b)return!1
o.a1("{")
for(p='"';q<s;q+=2,p=',"'){o.a1(p)
o.fA(A.aH(r[q]))
o.a1('":')
o.cc(r[q+1])}o.a1("}")
return!0}}
A.lW.prototype={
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
A.lU.prototype={
gea(){var s=this.c
return s instanceof A.a_?s.j(0):null},
kX(a){this.c.br(B.d.j(a))},
a1(a){this.c.br(a)},
cd(a,b,c){this.c.br(B.a.p(a,b,c))},
H(a){this.c.H(a)}}
A.fV.prototype={
v(a,b){this.aT(b,0,b.length,!1)},
eG(){return new A.mf(new A.a_(""),this)}}
A.ly.prototype={
D(){this.a.$0()},
H(a){var s=this.b,r=A.al(a)
s.a+=r},
br(a){this.b.a+=a}}
A.mf.prototype={
D(){if(this.a.a.length!==0)this.cq()
this.b.D()},
H(a){var s=this.a,r=A.al(a)
if((s.a+=r).length>16)this.cq()},
br(a){if(this.a.a.length!==0)this.cq()
this.b.v(0,a)},
cq(){var s=this.a,r=s.a
s.a=""
this.b.v(0,r.charCodeAt(0)==0?r:r)}}
A.es.prototype={
D(){},
aT(a,b,c,d){var s,r,q
if(b!==0||c!==a.length)for(s=this.a,r=b;r<c;++r){q=A.al(a.charCodeAt(r))
s.a+=q}else this.a.a+=a
if(d)this.D()},
v(a,b){this.a.a+=b},
ju(a){return new A.hC(new A.eE(a),this,this.a)},
eG(){return new A.ly(this.gjx(),this.a)}}
A.hC.prototype={
D(){this.a.k8(this.c)
this.b.D()},
v(a,b){this.aT(b,0,b.length,!1)},
aT(a,b,c,d){var s=this.c,r=this.a.dO(a,b,c,!1)
s.a+=r
if(d)this.D()}}
A.l9.prototype={
aF(a){return B.M.aW(a)}}
A.lb.prototype={
aW(a){var s,r,q=A.bf(0,null,a.length)
if(q===0)return new Uint8Array(0)
s=new Uint8Array(q*3)
r=new A.hB(s)
if(r.dT(a,0,q)!==q)r.bN()
return B.k.b5(s,0,r.b)},
ak(a){return new A.mr(new A.lv(a),new Uint8Array(1024))}}
A.hB.prototype={
bN(){var s=this,r=s.c,q=s.b,p=s.b=q+1
r.$flags&2&&A.a1(r)
r[q]=239
q=s.b=p+1
r[p]=191
s.b=q+1
r[q]=189},
eA(a,b){var s,r,q,p,o=this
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
return!0}else{o.bN()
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
if(k.eA(o,a.charCodeAt(m)))p=m}else if(n===56320){if(k.b+3>q)break
k.bN()}else if(o<=2047){n=k.b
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
A.mr.prototype={
D(){if(this.a!==0){this.aT("",0,0,!0)
return}this.d.a.D()},
aT(a,b,c,d){var s,r,q,p,o,n=this
n.b=0
s=b===c
if(s&&!d)return
r=n.a
if(r!==0){if(n.eA(r,!s?a.charCodeAt(b):0))++b
n.a=0}s=n.d
r=n.c
q=c-1
p=r.length-3
do{b=n.dT(a,b,c)
o=d&&b===c
if(b===q&&(a.charCodeAt(b)&64512)===55296){if(d&&n.b<p)n.bN()
else n.a=a.charCodeAt(b);++b}s.v(0,B.k.b5(r,0,n.b))
if(o)s.D()
n.b=0}while(b<c)
if(d)n.D()}}
A.la.prototype={
aW(a){return new A.eE(this.a).dO(a,0,null,!0)},
ak(a){return a.ju(this.a)}}
A.eE.prototype={
dO(a,b,c,d){var s,r,q,p,o,n,m=this,l=A.bf(b,c,J.aa(a))
if(b===l)return""
if(a instanceof Uint8Array){s=a
r=s
q=0}else{r=A.vO(a,b,l)
l-=b
q=b
b=0}if(d&&l-b>=15){p=m.a
o=A.vN(p,r,b,l)
if(o!=null){if(!p)return o
if(o.indexOf("\ufffd")<0)return o}}o=m.ct(r,b,l,d)
p=m.b
if((p&1)!==0){n=A.qV(p)
m.b=0
throw A.a(A.W(n,a,q+m.c))}return o},
ct(a,b,c,d){var s,r,q=this
if(c-b>1000){s=B.b.V(b+c,2)
r=q.ct(a,b,s,!1)
if((q.b&1)!==0)return r
return r+q.ct(a,s,c,d)}return q.jL(a,b,c,d)},
k8(a){var s,r=this.b
this.b=0
if(r<=32)return
if(this.a){s=A.al(65533)
a.a+=s}else throw A.a(A.W(A.qV(77),null,null))},
jL(a,b,c,d){var s,r,q,p,o,n,m,l=this,k=65533,j=l.b,i=l.c,h=new A.a_(""),g=b+1,f=a[b]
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
A.hE.prototype={}
A.O.prototype={
aG(a){return A.fb(this.b-a.b,this.a-a.a)},
M(a,b){if(b==null)return!1
return b instanceof A.O&&this.a===b.a&&this.b===b.b&&this.c===b.c},
gB(a){return A.by(this.a,this.b,B.i,B.i)},
f7(a){var s=this.a,r=a.a
if(s>=r)s=s===r&&this.b<a.b
else s=!0
return s},
f6(a){var s=this.a,r=a.a
if(s<=r)s=s===r&&this.b>a.b
else s=!0
return s},
ft(){var s=this
if(s.c)return new A.O(s.a,s.b,!1)
return s},
df(){var s=this
if(s.c)return s
return new A.O(s.a,s.b,!0)},
j(a){var s=this,r=A.pO(A.dO(s)),q=A.b8(A.kt(s)),p=A.b8(A.ks(s)),o=A.b8(A.oL(s)),n=A.b8(A.oM(s)),m=A.b8(A.q8(s)),l=A.iP(A.q7(s)),k=s.b,j=k===0?"":A.iP(k)
k=r+"-"+q
if(s.c)return k+"-"+p+" "+o+":"+n+":"+m+"."+l+j+"Z"
else return k+"-"+p+" "+o+":"+n+":"+m+"."+l+j},
fs(){var s=this,r=A.dO(s)>=-9999&&A.dO(s)<=9999?A.pO(A.dO(s)):A.tZ(A.dO(s)),q=A.b8(A.kt(s)),p=A.b8(A.ks(s)),o=A.b8(A.oL(s)),n=A.b8(A.oM(s)),m=A.b8(A.q8(s)),l=A.iP(A.q7(s)),k=s.b,j=k===0?"":A.iP(k)
k=r+"-"+q
if(s.c)return k+"-"+p+"T"+o+":"+n+":"+m+"."+l+j+"Z"
else return k+"-"+p+"T"+o+":"+n+":"+m+"."+l+j}}
A.iQ.prototype={
$1(a){if(a==null)return 0
return A.co(a)},
$S:37}
A.iR.prototype={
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
A.lB.prototype={
j(a){return this.S()}}
A.J.prototype={
gb4(){return A.uG(this)}}
A.eT.prototype={
j(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.fh(s)
return"Assertion failed"}}
A.bl.prototype={}
A.aO.prototype={
gcw(){return"Invalid argument"+(!this.a?"(s)":"")},
gcv(){return""},
j(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.d(p),n=s.gcw()+q+o
if(!s.a)return n
return n+s.gcv()+": "+A.fh(s.gd3())},
gd3(){return this.b}}
A.cK.prototype={
gd3(){return this.b},
gcw(){return"RangeError"},
gcv(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.d(q):""
else if(q==null)s=": Not greater than or equal to "+A.d(r)
else if(q>r)s=": Not in inclusive range "+A.d(r)+".."+A.d(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.d(r)
return s}}
A.fp.prototype={
gd3(){return this.b},
gcw(){return"RangeError"},
gcv(){if(this.b<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gk(a){return this.f}}
A.dX.prototype={
j(a){return"Unsupported operation: "+this.a}}
A.fW.prototype={
j(a){return"UnimplementedError: "+this.a}}
A.bj.prototype={
j(a){return"Bad state: "+this.a}}
A.f5.prototype={
j(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.fh(s)+"."}}
A.fK.prototype={
j(a){return"Out of Memory"},
gb4(){return null},
$iJ:1}
A.dR.prototype={
j(a){return"Stack Overflow"},
gb4(){return null},
$iJ:1}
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
k=""}return g+l+B.a.p(e,i,j)+k+"\n"+B.a.cg(" ",f-i+l.length)+"^\n"}else return f!=null?g+(" (at offset "+A.d(f)+")"):g}}
A.f.prototype={
ab(a,b,c){return A.k7(this,b,A.o(this).i("f.E"),c)},
dh(a,b){return new A.aU(this,b,A.o(this).i("aU<f.E>"))},
t(a,b){var s
for(s=this.gq(this);s.m();)if(J.k(s.gn(),b))return!0
return!1},
cR(a,b){var s
for(s=this.gq(this);s.m();)if(b.$1(s.gn()))return!0
return!1},
de(a,b){var s=A.o(this).i("f.E")
if(b)s=A.aP(this,s)
else{s=A.aP(this,s)
s.$flags=1
s=s}return s},
gk(a){var s,r=this.gq(this)
for(s=0;r.m();)++s
return s},
gu(a){return!this.gq(this).m()},
gF(a){return!this.gu(this)},
a8(a,b){return A.qe(this,b,A.o(this).i("f.E"))},
gT(a){var s=this.gq(this)
if(!s.m())throw A.a(A.b0())
return s.gn()},
N(a,b){var s,r
A.aF(b,"index")
s=this.gq(this)
for(r=b;s.m();){if(r===0)return s.gn();--r}throw A.a(A.fq(b,b-r,this,null,"index"))},
j(a){return A.uh(this,"(",")")}}
A.R.prototype={
j(a){return"MapEntry("+A.d(this.a)+": "+A.d(this.b)+")"}}
A.E.prototype={
gB(a){return A.n.prototype.gB.call(this,0)},
j(a){return"null"}}
A.n.prototype={$in:1,
M(a,b){return this===b},
gB(a){return A.cJ(this)},
j(a){return"Instance of '"+A.fN(this)+"'"},
gJ(a){return A.nq(this)},
toString(){return this.j(this)}}
A.hx.prototype={
j(a){return""},
$iaR:1}
A.a_.prototype={
gk(a){return this.a.length},
br(a){var s=A.d(a)
this.a+=s},
H(a){var s=A.al(a)
this.a+=s},
j(a){var s=this.a
return s.charCodeAt(0)==0?s:s}}
A.l8.prototype={
$2(a,b){var s,r,q,p=B.a.bZ(b,"=")
if(p===-1){if(b!=="")a.l(0,A.mn(b,0,b.length,this.a,!0),"")}else if(p!==0){s=B.a.p(b,0,p)
r=B.a.R(b,p+1)
q=this.a
a.l(0,A.mn(s,0,s.length,q,!0),A.mn(r,0,r.length,q,!0))}return a},
$S:74}
A.l7.prototype={
$2(a,b){throw A.a(A.W("Illegal IPv6 address, "+a,this.a,b))},
$S:75}
A.eC.prototype={
ger(){var s,r,q,p,o=this,n=o.w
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
gfe(){var s,r,q=this,p=q.x
if(p===$){s=q.e
if(s.length!==0&&s.charCodeAt(0)===47)s=B.a.R(s,1)
r=s.length===0?B.a0:A.oH(new A.aj(A.c(s.split("/"),t.s),A.xd(),t.cs),t.N)
q.x!==$&&A.Y()
p=q.x=r}return p},
gB(a){var s,r=this,q=r.y
if(q===$){s=B.a.gB(r.ger())
r.y!==$&&A.Y()
r.y=s
q=s}return q},
gfj(){var s,r=this,q=r.z
if(q===$){s=r.f
s=A.qx(s==null?"":s)
r.z!==$&&A.Y()
q=r.z=new A.bE(s,t.dw)}return q},
gfw(){return this.b},
gbY(){var s=this.c
if(s==null)return""
if(B.a.E(s,"[")&&!B.a.P(s,"v",1))return B.a.p(s,1,s.length-1)
return s},
gd6(){var s=this.d
return s==null?A.qN(this.a):s},
gd7(){var s=this.f
return s==null?"":s},
gf_(){var s=this.r
return s==null?"":s},
gf5(){return this.a.length!==0},
gf2(){return this.c!=null},
gf4(){return this.f!=null},
gf3(){return this.r!=null},
j(a){return this.ger()},
M(a,b){var s,r,q,p=this
if(b==null)return!1
if(p===b)return!0
s=!1
if(t.dD.b(b))if(p.a===b.gdl())if(p.c!=null===b.gf2())if(p.b===b.gfw())if(p.gbY()===b.gbY())if(p.gd6()===b.gd6())if(p.e===b.gfd()){r=p.f
q=r==null
if(!q===b.gf4()){if(q)r=""
if(r===b.gd7()){r=p.r
q=r==null
if(!q===b.gf3()){s=q?"":r
s=s===b.gf_()}}}}return s},
$ifZ:1,
gdl(){return this.a},
gfd(){return this.e}}
A.l6.prototype={
gfv(){var s,r,q,p,o=this,n=null,m=o.c
if(m==null){m=o.a
s=o.b[0]+1
r=B.a.aX(m,"?",s)
q=m.length
if(r>=0){p=A.eD(m,r+1,q,256,!1,!1)
q=r}else p=n
m=o.c=new A.h9("data","",n,n,A.eD(m,s,q,128,!1,!1),p,n)}return m},
j(a){var s=this.a
return this.b[0]===-1?"data:"+s:s}}
A.ht.prototype={
gf5(){return this.b>0},
gf2(){return this.c>0},
gf4(){return this.f<this.r},
gf3(){return this.r<this.a.length},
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
gbY(){var s=this.c
return s>0?B.a.p(this.a,s,this.d):""},
gd6(){var s,r=this
if(r.c>0&&r.d+1<r.e)return A.co(B.a.p(r.a,r.d+1,r.e))
s=r.b
if(s===4&&B.a.E(r.a,"http"))return 80
if(s===5&&B.a.E(r.a,"https"))return 443
return 0},
gfd(){return B.a.p(this.a,this.e,this.f)},
gd7(){var s=this.f,r=this.r
return s<r?B.a.p(this.a,s+1,r):""},
gf_(){var s=this.r,r=this.a
return s<r.length?B.a.R(r,s+1):""},
gfe(){var s,r,q=this.e,p=this.f,o=this.a
if(B.a.P(o,"/",q))++q
if(q===p)return B.a0
s=A.c([],t.s)
for(r=q;r<p;++r)if(o.charCodeAt(r)===47){s.push(B.a.p(o,q,r))
q=r+1}s.push(B.a.p(o,q,p))
return A.oH(s,t.N)},
gfj(){if(this.f>=this.r)return B.bu
return new A.bE(A.qx(this.gd7()),t.dw)},
gB(a){var s=this.x
return s==null?this.x=B.a.gB(this.a):s},
M(a,b){if(b==null)return!1
if(this===b)return!0
return t.dD.b(b)&&this.a===b.j(0)},
j(a){return this.a},
$ifZ:1}
A.h9.prototype={}
A.bA.prototype={}
A.ki.prototype={
j(a){return"Promise was rejected with a value of `"+(this.a?"undefined":"null")+"`."}}
A.nz.prototype={
$1(a){var s,r,q,p
if(A.rg(a))return a
s=this.a
if(s.A(a))return s.h(0,a)
if(t.f.b(a)){r={}
s.l(0,a,r)
for(s=a.gL(),s=s.gq(s);s.m();){q=s.gn()
r[q]=this.$1(a.h(0,q))}return r}else if(t.hf.b(a)){p=[]
s.l(0,a,p)
B.c.aS(p,J.ov(a,this,t.z))
return p}else return a},
$S:76}
A.nH.prototype={
$1(a){return this.a.aE(a)},
$S:20}
A.nI.prototype={
$1(a){if(a==null)return this.a.bg(new A.ki(a===undefined))
return this.a.bg(a)},
$S:20}
A.lQ.prototype={
kr(a){if(a<=0||a>4294967296)throw A.a(A.uM("max must be in range 0 < max \u2264 2^32, was "+a))
return Math.random()*a>>>0}}
A.fe.prototype={}
A.hu.prototype={}
A.ce.prototype={
gk(a){return this.a.gk(0)},
kD(a){var s,r=this.c
if(r<=0)return!0
s=this.dS(r-1)
this.a.bz(a)
return s},
dS(a){var s,r,q
for(s=this.a,r=!1;(s.c-s.b&s.a.length-1)>>>0>a;r=!0){q=s.fm()
A.eM(q.b,q.c,null)}return r}}
A.iC.prototype={
kE(a,b,c){this.a.aw(a,new A.iD()).kD(new A.hu(b,c,$.x))},
kd(a){var s,r,q,p,o,n,m,l="Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (arguments must be a two-element list, channel name and new capacity)",k="Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (arguments must be a two-element list, channel name and flag state)",j=J.tz(B.a4.gaD(a),a.byteOffset,a.byteLength)
if(j[0]===7){s=j[1]
if(s>=254)throw A.a(A.a8("Unrecognized message sent to dev.flutter/channel-buffers (method name too long)"))
r=2+s
q=B.l.aF(B.k.b5(j,2,r))
switch(q){case"resize":if(j[r]!==12)throw A.a(A.a8(l))
p=r+1
if(j[p]<2)throw A.a(A.a8(l));++p
if(j[p]!==7)throw A.a(A.a8("Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (first argument must be a string)"));++p
o=j[p]
if(o>=254)throw A.a(A.a8("Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (channel name must be less than 254 characters long)"));++p
r=p+o
n=B.l.aF(B.k.b5(j,p,r))
if(j[r]!==3)throw A.a(A.a8("Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (second argument must be an integer in the range 0 to 2147483647)"))
this.fn(n,a.getUint32(r+1,B.Q===$.rT()))
break
case"overflow":if(j[r]!==12)throw A.a(A.a8(k))
p=r+1
if(j[p]<2)throw A.a(A.a8(k));++p
if(j[p]!==7)throw A.a(A.a8("Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (first argument must be a string)"));++p
o=j[p]
if(o>=254)throw A.a(A.a8("Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (channel name must be less than 254 characters long)"));++p
r=p+o
B.l.aF(B.k.b5(j,p,r))
r=j[r]
if(r!==1&&r!==2)throw A.a(A.a8("Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (second argument must be a boolean)"))
break
default:throw A.a(A.a8("Unrecognized method '"+q+"' sent to dev.flutter/channel-buffers"))}}else{m=A.c(B.l.aF(j).split("\r"),t.s)
if(m.length===3&&m[0]==="resize")this.fn(m[1],A.co(m[2]))
else throw A.a(A.a8("Unrecognized message "+A.d(m)+" sent to dev.flutter/channel-buffers."))}},
fn(a,b){var s=this.a,r=s.h(0,a)
if(r==null)s.l(0,a,new A.ce(A.dB(b,t.ah),b))
else{r.c=b
r.dS(b)}}}
A.iD.prototype={
$0(){return new A.ce(A.dB(1,t.ah),1)},
$S:104}
A.fI.prototype={
aJ(a,b){return B.d.aJ(this.a,b.gl0())&&B.d.aJ(this.b,b.gl1())},
M(a,b){if(b==null)return!1
return b instanceof A.fI&&b.a===this.a&&b.b===this.b},
gB(a){return A.by(this.a,this.b,B.i,B.i)},
j(a){return"OffsetBase("+B.d.az(this.a,1)+", "+B.d.az(this.b,1)+")"}}
A.cH.prototype={
M(a,b){if(b==null)return!1
return b instanceof A.cH&&b.a===this.a&&b.b===this.b},
gB(a){return A.by(this.a,this.b,B.i,B.i)},
j(a){return"Offset("+B.d.az(this.a,1)+", "+B.d.az(this.b,1)+")"}}
A.bh.prototype={
M(a,b){if(b==null)return!1
return b instanceof A.bh&&b.a===this.a&&b.b===this.b},
gB(a){return A.by(this.a,this.b,B.i,B.i)},
j(a){return"Size("+B.d.az(this.a,1)+", "+B.d.az(this.b,1)+")"}}
A.dx.prototype={
S(){return"KeyEventType."+this.b},
gkm(){switch(this.a){case 0:var s="Key Down"
break
case 1:s="Key Up"
break
case 2:s="Key Repeat"
break
default:s=null}return s}}
A.jM.prototype={
S(){return"KeyEventDeviceType."+this.b}}
A.aq.prototype={
ik(){var s=this.e,r=B.b.c9(s,16),q=B.d.eZ(s/4294967296)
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
hM(){var s,r=this.f
A:{if(r==null){s="<none>"
break A}if("\n"===r){s='"\\n"'
break A}if("\t"===r){s='"\\t"'
break A}if("\r"===r){s='"\\r"'
break A}if("\b"===r){s='"\\b"'
break A}if("\f"===r){s='"\\f"'
break A}s='"'+r+'"'
break A}return s},
iL(){var s=this.f
if(s==null)return""
return" (0x"+new A.aj(new A.bV(s),new A.jL(),t.e8.i("aj<y.E,b>")).ag(0," ")+")"},
j(a){var s=this,r=s.b.gkm(),q=B.b.c9(s.d,16),p=s.ik(),o=s.hM(),n=s.iL(),m=s.r?", synthesized":""
return"KeyData("+r+", physical: 0x"+q+", logical: "+p+", character: "+o+n+m+")"}}
A.jL.prototype={
$1(a){return B.a.b0(B.b.c9(a,16),2,"0")},
$S:78}
A.kn.prototype={}
A.b6.prototype={
S(){return"AppLifecycleState."+this.b}}
A.cC.prototype={
gc1(){var s=this.a,r=B.bq.h(0,s)
return r==null?s:r},
gbh(){var s=this.c,r=B.bw.h(0,s)
return r==null?s:r},
M(a,b){var s=this
if(b==null)return!1
if(s===b)return!0
return b instanceof A.cC&&b.gc1()===s.gc1()&&b.b==s.b&&b.gbh()==s.gbh()},
gB(a){return A.by(this.gc1(),this.b,this.gbh(),B.i)},
j(a){var s=this,r=s.gc1(),q=s.b
if(q!=null&&q.length!==0)r+="_"+q
if(s.c!=null&&s.gbh().length!==0)r+="_"+A.d(s.gbh())
return r.charCodeAt(0)==0?r:r}}
A.cP.prototype={
j(a){return"ViewFocusEvent(viewId: "+this.a+", state: "+this.b.j(0)+", direction: "+this.c.j(0)+")"}}
A.h1.prototype={
S(){return"ViewFocusState."+this.b}}
A.dY.prototype={
S(){return"ViewFocusDirection."+this.b}}
A.be.prototype={
S(){return"PointerChange."+this.b}}
A.bz.prototype={
S(){return"PointerDeviceKind."+this.b}}
A.dN.prototype={
S(){return"PointerSignalKind."+this.b}}
A.cb.prototype={
j(a){return"PointerData(viewId: "+this.a+", x: "+A.d(this.x)+", y: "+A.d(this.y)+")"}}
A.cI.prototype={}
A.iX.prototype={}
A.eW.prototype={
S(){return"Brightness."+this.b}}
A.i9.prototype={
ce(a){var s,r,q,p
if(A.oS(a).gf5())return A.qT(4,a,B.l,!1)
s=this.b
if(s==null){s=v.G
r=s.window.document.querySelector("meta[name=assetBase]")
q=r==null?null:r.content
p=q==null
if(!p)s.window.console.warn("The `assetBase` meta tag is now deprecated.\nUse engineInitializer.initializeEngine(config) instead.\nSee: https://docs.flutter.dev/development/platform-integration/web/initialization")
s=this.b=p?"":q}return A.qT(4,s+"assets/"+a,B.l,!1)}}
A.dc.prototype={
S(){return"BrowserEngine."+this.b}}
A.bd.prototype={
S(){return"OperatingSystem."+this.b}}
A.is.prototype={
gcN(){var s=this.b
return s===$?this.b=v.G.window.navigator.userAgent:s},
ga4(){var s,r,q,p=this,o=p.d
if(o===$){s=v.G.window.navigator.vendor
r=p.gcN()
q=p.jO(s,r.toLowerCase())
p.d!==$&&A.Y()
p.d=q
o=q}r=o
return r},
jO(a,b){if(a==="Google Inc.")return B.w
else if(a==="Apple Computer, Inc.")return B.p
else if(B.a.t(b,"Edg/"))return B.w
else if(a===""&&B.a.t(b,"firefox"))return B.t
A.nG("WARNING: failed to detect current browser engine. Assuming this is a Chromium-compatible browser.")
return B.w},
ga_(){var s,r,q=this,p=q.f
if(p===$){s=q.jP()
q.f!==$&&A.Y()
q.f=s
p=s}r=p
return r},
jP(){var s,r,q=v.G,p=q.window
p=p.navigator.platform
p.toString
s=p
if(B.a.E(s,"Mac")){q=q.window
q=q.navigator.maxTouchPoints
q=q==null?null:J.a3(q)
r=q
if((r==null?0:r)>2)return B.o
return B.q}else if(B.a.t(s.toLowerCase(),"iphone")||B.a.t(s.toLowerCase(),"ipad")||B.a.t(s.toLowerCase(),"ipod"))return B.o
else{q=this.gcN()
if(B.a.t(q,"Android"))return B.E
else if(B.a.E(s,"Linux"))return B.A
else if(B.a.E(s,"Win"))return B.F
else return B.a6}}}
A.nf.prototype={
$1(a){return this.fG(a)},
$0(){return this.$1(null)},
fG(a){var s=0,r=A.t(t.H)
var $async$$1=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:s=2
return A.i(A.nv(a),$async$$1)
case 2:return A.q(null,r)}})
return A.r($async$$1,r)},
$S:79}
A.ng.prototype={
$0(){var s=0,r=A.t(t.H),q=this
var $async$$0=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:q.a.$0()
s=2
return A.i(A.pe(),$async$$0)
case 2:q.b.$0()
return A.q(null,r)}})
return A.r($async$$0,r)},
$S:18}
A.kW.prototype={}
A.nD.prototype={
$2(a,b){var s=$.B;(s==null?$.B=new A.S(A.c([],t.P)):s).ar("Failed to initialize Domicile",a,b,null)},
$S:80}
A.j2.prototype={
au(){var s=0,r=A.t(t.H),q=1,p=[],o=this,n,m,l,k,j,i,h,g,f,e
var $async$au=A.u(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:h=v.G
g=h.document.querySelector('meta[name="api-url"]')
f=g==null?null:g.getAttribute("content")
if(f==null)f=""
g=new A.bu(f,new A.O(A.dg(0,0,!1),0,!1),A.dB(null,t.u))
o.a=g
g.c_()
g=$.d8()
l=o.a
g.a.l(0,A.as(t.J),l)
l=new A.ib(o.a)
o.b=l
l.c_()
l=A.qi()
o.c=l
s=2
return A.i(A.jt(A.c([l.aH("domicile_gate"),o.c.aH("domicile_shell"),o.c.aH("domicile_app_links")],t.g5),t.U),$async$au)
case 2:k=h.document.getElementById("app")
if(k==null){g=h.document.body
g.toString
k=g}k.textContent=""
j=h.window.localStorage.getItem("auth_token")
n=null
s=j!=null&&j.length!==0?3:4
break
case 3:q=6
s=9
return A.i(o.b.bt(),$async$au)
case 9:n=b
q=1
s=8
break
case 6:q=5
e=p.pop()
h=h.window
m=h.localStorage.getItem("current_user")
if(m!=null)n=t.a.a(B.e.X(m,null))
s=8
break
case 5:s=1
break
case 8:case 4:s=10
return A.i(o.bH(),$async$au)
case 10:s=n==null?11:13
break
case 11:s=14
return A.i(o.bJ(k),$async$au)
case 14:s=12
break
case 13:s=15
return A.i(o.aQ(k,n),$async$au)
case 15:case 12:return A.q(null,r)
case 1:return A.p(p.at(-1),r)}})
return A.r($async$au,r)},
bH(){var s=0,r=A.t(t.H),q=1,p=[],o=this,n,m,l,k,j,i,h,g
var $async$bH=A.u(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:q=3
j=o.a
j===$&&A.I()
s=6
return A.i(j.aj("/site-config"),$async$bH)
case 6:n=b
j=t.f
m=j.b(J.a2(n,"site"))?j.a(J.a2(n,"site")).Y(0,t.N,t.z):B.z
j=J.a2(m,"name")
i=j==null?J.a2(n,"name"):j
l=i==null?J.a2(n,"title"):i
if(typeof l=="string"&&l.length!==0)o.d=l
k=new A.j3(n,m)
o.e=k.$1("village")
o.f=k.$1("social")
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
ej(a,b){var s=v.G.document.createElement("template")
s.innerHTML=b
a.append(s.content.cloneNode(!0))},
bJ(a){return this.iS(a)},
iS(a){var s=0,r=A.t(t.H),q,p=this,o,n
var $async$bJ=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:n=p.c
n===$&&A.I()
s=3
return A.i(n.bn("domicile_gate",A.a9(["site_name",p.d],t.N,t.z)),$async$bJ)
case 3:o=c
if(o==null){a.textContent="Member space unavailable."
s=1
break}p.ej(a,o)
n=a.querySelector("[data-domicile-signin]")
if(n!=null)A.ar(n,"click",new A.j4(),!1)
case 1:return A.q(q,r)}})
return A.r($async$bJ,r)},
aQ(a,b){return this.iV(a,b)},
iV(a8,a9){var s=0,r=A.t(t.H),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7
var $async$aQ=A.u(function(b1,b2){if(b1===1)return A.p(b2,r)
for(;;)switch(s){case 0:a6=A.aI(a9.h(0,"name"))
if(a6==null)a6="Member"
i=$.aC()
h=p.c
h===$&&A.I()
g=t.N
f=t.z
s=3
return A.i(h.bn("domicile_shell",A.a9(["site_name",p.d,"user_name",a6,"village",p.e,"social",p.f],g,f)),$async$aQ)
case 3:e=b2
if(e==null){a8.textContent="Member space unavailable."
s=1
break}p.ej(a8,e)
h=a8.querySelector("[data-domicile-signout]")
if(h!=null)A.ar(h,"click",new A.j5(p),!1)
d=a8.querySelector("[data-domicile-apps-out]")
h=i.a
h===$&&A.I()
h.f.l(0,"apps",new A.j6(d))
o=a8.querySelector("[data-domicile-views]")
s=4
return A.i(i.cb(),$async$aQ)
case 4:c=b2
b=$.rR()
n=0
a=J.ai(c),a0=t.f,a1=t.P
case 5:if(!a.m()){s=6
break}a2=a.gn()
a3=a2.h(0,"id")
m=J.A(a3==null?"":a3)
l=B.bv.h(0,m)
if(J.aa(m)===0||l==null||o==null){s=5
break}a4=a2.h(0,"requires")
a7=a0.b(a4)
if(a7){s=7
break}else b2=a7
s=8
break
case 7:s=9
return A.i(b.bX(a4.Y(0,g,f)),$async$aQ)
case 9:b2=!b2
case 8:if(b2){s=5
break}a3=A.d(m)
a2=a2.h(0,"label")
k=new A.cL("domicile-"+a3,B.bN,A.a9(["title",J.A(a2==null?m:a2)],g,f),B.z)
try{o.append(l.$2(k,null));++n}catch(b0){j=A.Q(b0)
a2=A.d(m)
a3=$.B
if(a3==null)a3=$.B=new A.S(A.c([],a1))
if(a3.a<=3)a3.aP("ERROR",'domicile view "'+a2+'" failed to render',j,null,null)}s=5
break
case 6:if(J.k(n,0)&&o!=null)o.innerHTML='<p style="opacity:0.7;">No member views are configured for this site yet.</p>'
h.fM(a8)
h.fV(B.aF)
case 1:return A.q(q,r)}})
return A.r($async$aQ,r)}}
A.j3.prototype={
$1(a){var s=this.a.h(0,a),r=s==null?this.b.h(0,a):s
return J.k(r,!0)||J.k(r,"true")||J.k(r,1)},
$S:81}
A.j4.prototype={
$1(a){var s,r=v.G
r.window.__trellisPostAuthNext=r.window.location.pathname
s=r.document.getElementById("login-modal")
if(s!=null)s.remove()
r=r.document.body
if(r!=null)r.append(A.xT(B.a1))
return null},
$S:1}
A.j5.prototype={
$1(a){return this.fD(a)},
fD(a){var s=0,r=A.t(t.H),q=this,p
var $async$$1=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:p=q.a.b
p===$&&A.I()
s=2
return A.i(p.c2(),$async$$1)
case 2:v.G.window.location.href="/"
return A.q(null,r)}})
return A.r($async$$1,r)},
$S:11}
A.j6.prototype={
$1(a){var s,r,q,p=this.a
if(p==null)return
s=A.c([],t.gE)
r=new A.j7(a,s)
r.$2("dashboard","Dashboard")
r.$2("office","Office")
r.$2("site","Site")
q=A.ql("domicile_app_links",A.a9(["links",s,"show_empty",s.length===0],t.N,t.z))
if(q!=null)p.innerHTML=q},
$S:2}
A.j7.prototype={
$2(a,b){var s,r,q=this.a.h(0,a)
if(!t.f.b(q))return
if(!J.k(q.h(0,"available"),!0))return
s=q.h(0,"href")
r=J.A(s==null?"":s)
if(r.length===0)return
s=t.N
this.b.push(A.a9(["label",b,"href",r],s,s))},
$S:84}
A.S.prototype={
fQ(a){var s,r,q
this.a=a
B.c.K($.pl().a)
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.M)(s),++q)s[q].kv()},
ap(a,b,c,d){if(this.a<=0)this.aP("DEBUG",a,b,c,d)},
aY(a,b,c,d){if(this.a<=1)this.aP("INFO",a,b,c,d)},
ar(a,b,c,d){if(this.a<=3)this.aP("ERROR",a,b,c,d)},
aP(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i=new A.O(Date.now(),0,!1).fs()
A.nG("[Trellis] ["+i+"] ["+a+"] "+b)
s=c==null
if(!s)A.nG("  Error: "+A.d(c))
r=d==null
if(!r)A.nG("  Stack trace: "+d.j(0))
s=s?null:J.A(c)
q=new A.dD(i,a,b,e,s,r?null:d.j(0))
s=$.pl()
p=s.a
p.push(q)
r=p.length
if(r>1000)B.c.b1(p,0,r-1000)
s.b.v(0,q)
for(s=this.b,r=s.length,p=t.K,o=t.X,n=v.G,m=0;m<s.length;s.length===r||(0,A.M)(s),++m){l=s[m]
l.j5(q.fu())
k=l.a
if(k===$){j=new n.BroadcastChannel("trellis:logger_stream")
l.a!==$&&A.Y()
l.a=j
k=j}k.postMessage(A.a0(A.us(q.fu(),p,o)))}}}
A.kC.prototype={
dg(a){var s=this.a
if(s.a<=2)s.aP("WARN",a,null,null,this.b)
return null}}
A.ib.prototype={
c2(){var s=0,r=A.t(t.H),q=1,p=[],o=[],n=this,m,l
var $async$c2=A.u(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:q=3
s=6
return A.i(n.a.ky("/auth/logout"),$async$c2)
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
n.eN()
s=o.pop()
break
case 5:return A.q(null,r)
case 1:return A.p(p.at(-1),r)}})
return A.r($async$c2,r)},
eN(){this.b=null
this.a.eO()
var s=v.G.window.localStorage
s.removeItem("current_user")
s.removeItem("p2p_token")},
bt(){var s=0,r=A.t(t.a),q,p=2,o=[],n=this,m,l,k,j,i,h,g
var $async$bt=A.u(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:p=4
s=7
return A.i(n.a.aI("/auth/me"),$async$bt)
case 7:m=b
l=B.e.X(m,null)
i=t.a.a(l)
n.b=i
k=v.G.window.localStorage
k.setItem("current_user",B.e.aq(i,null))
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
c_(){var s,r=this.a
r.c_()
s=v.G.window.localStorage.getItem("current_user")
if(s!=null)this.b=t.a.a(B.e.X(s,null))
if(r.d==null)r.d=new A.ic(this)}}
A.ic.prototype={
$0(){var s,r=this.a,q=r.a.b!=null||r.b!=null
r.eN()
r=v.G
s=r.window.location.pathname
if(q&&B.a.E(s,"/dashboard"))r.window.location.href="/dashboard"},
$S:0}
A.ig.prototype={
h4(a,b,c){var s=$.pm()
new A.P(s,A.o(s).i("P<1>")).a5(new A.im(this))},
fM(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
this.kC()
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
kC(){this.d.a6(0,new A.ip())
this.y.a6(0,new A.iq())},
bd(a){return this.j7(a)},
j7(a){var s=0,r=A.t(t.H),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d
var $async$bd=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:f=n.d
e=A.ut(t.N)
e.aS(0,new A.U(f,A.o(f).i("U<1>")))
f=n.e
e.aS(0,new A.U(f,A.o(f).i("U<1>")))
m=e
if(m.a===0){s=1
break}for(f=m,f=A.qA(f,f.r,A.o(f).c),e=n.r,j=f.$ti.c;f.m();){i=f.d
e.h(0,i==null?j.a(i):i)}h=!1
if(!a)if(n.at!=null){f=Date.now()
e=n.at
e.toString
f=new A.O(f,0,!1).aG(e).a<2e6&&J.tA(m,n.x.geR())
h=f}if(h){n.bO(n.x)
s=1
break}p=4
s=7
return A.i(n.a.$1(m),$async$bd)
case 7:l=c
J.tB(l,new A.ij(n))
n.at=new A.O(Date.now(),0,!1)
n.bO(l)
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
return A.r($async$bd,r)},
bO(a){a.I(0,new A.il(this))},
iT(a,b){var s,r,q,p,o,n,m,l,k,j,i
if(b==null)return""
if(typeof b=="string"||typeof b=="number"||A.hJ(b))return A.d(b)
s=t.f
if(s.b(b)){r=b.h(0,"template")
q=b.h(0,"rows")
if(q==null)q=b.h(0,"data")
if(typeof r=="string"&&t.j.b(q)){this.jl(r)
p=new A.a_("")
for(o=J.an(q),n=o.gq(q),m=t.N,l=t.z,k=0;n.m();){j=n.gn()
if(s.b(j)){i=A.ql(r,j.Y(0,m,l))
if(i!=null){p.a+=i;++k}}}if(o.gF(q)&&k===0)return null
s=p.a
return s.charCodeAt(0)==0?s:s}if(b.h(0,"html")!=null)return A.d(b.h(0,"html"))
if(b.h(0,"value")!=null)return A.d(b.h(0,"value"))}$.pu().dg('bind "'+a+'": unhandled payload '+A.d(b))
return null},
jl(a){if(this.Q.t(0,a)||!this.z.v(0,a))return
A.qi().aH(a).ai(new A.ik(this,a),t.H)},
iX(a,b,c){var s
if(!a.classList.contains("trellis-bind-loaded"))a.classList.add("trellis-bind-loaded")
s=this.ax.kr(250)
if(s===0)this.ez(a,b,c)
else A.aT(A.fb(0,s),new A.ii(this,a,b,c))},
ez(a,b,c){var s,r,q=this
if(!a.isConnected)return
s=a.tagName.toUpperCase()
if(s==="INPUT"||s==="TEXTAREA"||s==="SELECT"){if(!J.k(a.value,b)){a.value=b
q.cz(a)}return}if(c){r=q.y
if(r.h(0,a)===b)return
if(!J.k(a.innerHTML,b)){a.innerHTML=b
q.cz(a)}r.l(0,a,b)}else{r=q.y
if(r.h(0,a)===b)return
if(!J.k(a.textContent,b)){a.textContent=b
q.cz(a)}r.l(0,a,b)}},
cz(a){a.classList.add("trellis-bind-flash")
A.aT(B.aG,new A.ih(a))},
fV(a){var s=this,r=s.ay
if(r!=null)r.a2()
s.ay=null
s.ay=A.v_(a,new A.ir(s))}}
A.im.prototype={
$1(a){var s=this.a
return s.bO(s.x)},
$S:31}
A.ip.prototype={
$2(a,b){var s=J.an(b)
s.a6(b,new A.io())
return s.gu(b)},
$S:85}
A.io.prototype={
$1(a){return!a.isConnected},
$S:86}
A.iq.prototype={
$2(a,b){return!a.isConnected},
$S:87}
A.ij.prototype={
$2(a,b){this.a.x.l(0,a,b)
return b},
$S:23}
A.il.prototype={
$2(a,b){var s,r,q,p,o,n,m,l=this.a
l.x.l(0,a,b)
l.e.h(0,a)
s=l.f.h(0,a)
if(s!=null&&t.f.b(b)){s.$1(b.Y(0,t.N,t.z))
return}r=l.d.h(0,a)
if(r==null||J.ou(r))return
l.r.h(0,a)
q=l.iT(a,b)
if(q==null)return
p=t.f.b(b)&&b.h(0,"template")!=null
o=A.aP(r,t.m)
n=o.length
m=0
for(;m<o.length;o.length===n||(0,A.M)(o),++m)l.iX(o[m],q,p)},
$S:23}
A.ik.prototype={
$1(a){var s=this.a,r=this.b
s.z.C(0,r)
s.Q.v(0,r)
s.bO(s.x)},
$S:89}
A.ii.prototype={
$0(){var s=this
return s.a.ez(s.b,s.c,s.d)},
$S:0}
A.ih.prototype={
$0(){var s=this.a
if(s.isConnected)s.classList.remove("trellis-bind-flash")},
$S:0}
A.ir.prototype={
$1(a){if(v.G.document.hidden)return
this.a.bd(!1)},
$S:90}
A.iT.prototype={
bX(a){return this.k0(a)},
k0(a1){var s=0,r=A.t(t.y),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
var $async$bX=A.u(function(a2,a3){if(a2===1){o.push(a3)
s=p}for(;;)switch(s){case 0:c=A.d(a1.h(0,"endpoint"))
b=a1.h(0,"path")
a=c+"|"+A.d(b==null?"":b)+"|"+A.d(a1.h(0,"expect"))
c=n.a
h=c.h(0,a)
if(h!=null&&new A.O(Date.now(),0,!1).aG(h.a).a<3e7){q=h.b
s=1
break}n.jm()
m=!1
b=a1.h(0,"endpoint")
g=b==null?null:J.A(b)
l=g==null?"":g
s=J.aa(l)!==0?3:4
break
case 3:p=6
k=$.d8().bs(t.J)
s=9
return A.i(k.aI(l),$async$bX)
case 9:j=a3
m=n.ip(j,a1)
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
d.ap("Dependency check failed ("+b+"): "+e,null,null,null)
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
return A.r($async$bX,r)},
ip(a,b){var s,r,q,p,o,n,m,l,k=b.h(0,"path"),j=k==null?null:J.A(k),i=j!=null&&j.length!==0,h=b.A("expect")
if(!i&&!h)return!0
s=null
try{s=B.e.X(a,null)}catch(r){return!1}q=s
if(i){k=t.f
if(!k.b(q))return!1
for(p=j.split("."),o=p.length,n=0;n<o;++n){m=p[n]
if(!k.b(q)||!q.A(m))return!1
q=q.h(0,m)}}l=!h||b.h(0,"expect")
if(J.k(l,"nonempty"))return this.ig(q)
return this.il(q,l)},
ig(a){if(t.j.b(a))return J.hS(a)
if(t.f.b(a))return a.gF(a)
if(typeof a=="string")return a.length!==0
return typeof a=="number"},
il(a,b){if(typeof a=="number"&&typeof b=="number")return a===b
return J.k(a,b)},
jm(){var s,r,q,p,o,n
if(this.b)return
this.b=!0
s=null
try{s=$.d8().bs(t.fp)}catch(r){return}if(!s.gl5())return
q=A.qv().gbY()
for(p=["content-updates."+q,"site-updates."+q,"social-updates."+q,"orgs-updates."+q,"village-updates."+q],o=0;o<5;++o){n=p[o]
s.kZ(n)}s.gl4().a5(new A.iU(this))}}
A.iU.prototype={
$1(a){var s=a.event
s.j(0)},
$S:2}
A.fa.prototype={
gaV(){var s,r=this.b
if(r!=null)return r
try{r=$.d8().bs(t.J)
this.b=r
return r}catch(s){return null}},
bB(a){return this.hQ(a)},
hQ(a){var s=0,r=A.t(t.a),q,p=this,o,n
var $async$bB=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:n=p.gaV()
if(n==null)throw A.a(A.az("No ApiClient available for the domicile bind channel"))
s=3
return A.i(n.aj("/domicile/bind?keys="+a.ag(0,",")),$async$bB)
case 3:o=c.h(0,"bind_data")
if(t.f.b(o)){q=o.Y(0,t.N,t.z)
s=1
break}throw A.a(A.az("bind channel returned no bind_data"))
case 1:return A.q(q,r)}})
return A.r($async$bB,r)},
bE(){var s=0,r=A.t(t.c9),q,p=2,o=[],n=this,m,l,k,j,i,h,g
var $async$bE=A.u(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:h=n.gaV()
if(h==null){q=null
s=1
break}p=4
s=7
return A.i(h.aj("/site-config"),$async$bE)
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
cb(){var s=0,r=A.t(t.fO),q,p=this,o,n,m,l,k,j,i,h
var $async$cb=A.u(function(a,b){if(a===1)return A.p(b,r)
for(;;)switch(s){case 0:k=p.d
s=3
return A.i(k==null?p.d=p.bE():k,$async$cb)
case 3:j=b
i=A.c([],t.c7)
h=j==null?null:j.h(0,"views")
if(t.j.b(h))for(k=J.ai(h),o=t.f,n=t.N,m=t.z;k.m();){l=k.gn()
if(o.b(l))i.push(l.Y(0,n,m))
else if(typeof l=="string"&&l.length!==0)i.push(A.a9(["id",l],n,m))}q=i
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$cb,r)},
c6(a){var s=this.a
s===$&&A.I()
s.x.C(0,a)
return s.bd(!0)}}
A.kI.prototype={
bs(a){var s=this.a.h(0,A.as(a))
if(s==null)throw A.a(A.az("Service Locator: No instance registered for type "+A.as(a).j(0)+". Make sure it is initialized in main.dart."))
return a.a(s)}}
A.cL.prototype={
dd(){var s=this,r=A.j(t.N,t.z)
r.l(0,"id",s.a)
r.l(0,"type",s.b.b)
r.l(0,"config",s.c)
r.l(0,"content",s.d)
return r}}
A.kD.prototype={
S(){return"SectionType."+this.b},
j(a){return this.b}}
A.k3.prototype={}
A.dD.prototype={
fu(){var s,r=this,q=A.j(t.N,t.z)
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
A.bo.prototype={
bk(a){var s,r,q,p,o,n,m,l,k,j=this
if(a==="this"||a===".")return j.a
s=a.split(".")
r=j.a
for(q=s.length,p=t.j,o=t.f,n=0;n<q;++n){m=s[n]
if(o.b(r)&&r.A(m))r=r.h(0,m)
else{l=p.b(r)
if(l&&m==="length")r=J.aa(r)
else if(l&&A.wt(m)){k=A.co(m)
if(k<0||k>=J.aa(r)){q=j.b
return q==null?null:q.bk(a)}r=J.a2(r,k)}else{q=j.b
return q==null?null:q.bk(a)}}}return r}}
A.mY.prototype={
$1(a){return a>=48&&a<=57},
$S:92}
A.ck.prototype={}
A.bI.prototype={}
A.eF.prototype={}
A.cX.prototype={}
A.eq.prototype={}
A.hr.prototype={
bo(a){return this.ae(this.bI(0,null).a,a)},
bI(a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=this,a4=null,a5=A.c([],t.r)
for(s=a3.a,r=s.length,q=a7!=null,p=t.N,o=a6;n=o<r,n;){m=B.a.aX(s,"{{",o)
if(m===-1){if(n)a5.push(new A.bI(B.a.R(s,o)))
return new A.br(a5,a4)}if(m>o)a5.push(new A.bI(B.a.p(s,o,m)))
n=$.t7()
l=B.a.R(s,m)
k=n.eY(l)
if(k==null){a5.push(new A.bI(l))
return new A.br(a5,a4)}n=k.b
l=n[1]
j=n[2]
i=B.a.a3(j==null?"":j)
h=m+n[0].length
if(B.a.E(i,"!")){o=h
continue}if(i==="else"&&q)return new A.br(a5,new A.eq(!0,h))
if(B.a.E(i,"#")){g=a3.iY(B.a.a3(B.a.R(i,1)))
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
a1=a3.io(b,d)
if(a1!=null)b=a1}else a0=a4
a5.push(new A.cX(f,e,c.a,a0))
o=b
continue}if(B.a.E(i,"^")){e=B.a.a3(B.a.R(i,1))
if(q&&a7.t(0,e))return new A.br(a5,new A.eq(!0,h))
a2=a3.bI(h,A.oG([e],p))
a5.push(new A.cX("if",e,B.bn,a2.a))
n=a2.b
o=n==null?a4:n.c
if(o==null)o=r
continue}if(B.a.E(i,"/")){e=B.a.a3(B.a.R(i,1))
if(q&&a7.t(0,e))return new A.br(a5,new A.eq(!1,h))
a5.push(new A.bI(B.a.p(s,m,h)))
o=h
continue}a5.push(new A.eF(i,l!=null))
o=h}return new A.br(a5,a4)},
io(a,b){var s,r,q=this.a
if(!B.a.P(q,"{{/",a))return null
s=a+3
r=B.a.aX(q,"}}",s)
if(r===-1)return null
return b.t(0,B.a.a3(B.a.p(q,s,r)))?r+2:null},
iY(a){if(B.a.E(a,"each "))return new A.bq("each",B.a.a3(B.a.R(a,5)))
if(B.a.E(a,"ifeq "))return new A.bq("ifeq",B.a.a3(B.a.R(a,5)))
if(B.a.E(a,"if "))return new A.bq("if",B.a.a3(B.a.R(a,3)))
return new A.bq("if",a)},
ae(a,b){var s,r,q,p,o,n,m,l,k=new A.a_("")
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.M)(a),++r){q=a[r]
p=q instanceof A.bI
o=p?q.a:null
if(p){p=A.d(o)
k.a+=p
continue}p=q instanceof A.eF
if(p){n=q.a
m=q.b}else{n=null
m=null}if(p){l=b.bk(n)
if(m)p=A.p6(l)
else{p=A.p6(l)
p=A.eO(p,"&","&amp;")
p=A.eO(p,"<","&lt;")
p=A.eO(p,">","&gt;")
p=A.eO(p,'"',"&quot;")
p=A.eO(p,"'","&#39;")}k.a+=p
continue}if(q instanceof A.cX){p=this.iU(q,b)
k.a+=p}}s=k.a
return s.charCodeAt(0)==0?s:s},
iU(a,b){var s,r,q,p,o,n,m,l,k,j,i=this,h=a.a
if(h==="ifeq"){h=a.b
s=B.a.bZ(h," ")
r=s<0
q=b.bk(r?h:B.a.p(h,0,s))
p=r?"":B.a.a3(B.a.R(h,s+1))
if(A.p6(q)===p)return i.ae(a.c,b)
h=a.d
return h!=null?i.ae(h,b):""}o=b.bk(a.b)
if(h==="each"){n=t.j.b(o)?o:B.n
h=J.at(n)
if(h.gu(n)){h=a.d
return h!=null?i.ae(h,b):""}for(r=t.N,m=t.K,l=a.c,k=0,j="";k<h.gk(n);++k)j+=i.ae(l,new A.bo(h.h(n,k),new A.bo(A.a9(["@index",k,"@first",k===0,"@last",k===h.gk(n)-1],r,m),b)))
return j.charCodeAt(0)==0?j:j}if(!A.wU(o)){h=a.d
return h!=null?i.ae(h,b):""}if(t.j.b(o)){for(h=J.at(o),r=a.c,m=t.N,l=t.K,k=0,j="";k<h.gk(o);++k)j+=i.ae(r,new A.bo(h.h(o,k),new A.bo(A.a9(["@index",k,"@first",k===0,"@last",k===h.gk(o)-1],m,l),b)))
return j.charCodeAt(0)==0?j:j}if(t.f.b(o))return i.ae(a.c,new A.bo(o,b))
return i.ae(a.c,b)}}
A.l5.prototype={
j(a){return"UnauthorizedException: "+this.a}}
A.bu.prototype={
c_(){var s=v.G.window.localStorage
this.b=s.getItem("auth_token")
this.c=s.getItem("refresh_token")},
fh(a,b){var s=v.G.window.localStorage
if(a!=null){this.b=a
s.setItem("auth_token",a)}if(b!=null){this.c=b
s.setItem("refresh_token",b)}},
eO(){this.c=this.b=null
var s=v.G.window.localStorage
s.removeItem("auth_token")
s.removeItem("refresh_token")},
an(a,b,c){var s=!0
return this.im(a,b,c)},
e7(a,b){return this.an(a,b,null)},
im(a,b,c){var s=0,r=A.t(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$an=A.u(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:i=!0
p=4
s=7
return A.i(n.cJ(a,b,c),$async$an)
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
return A.i(n.hp(),$async$an)
case 13:l=e
s=l?14:15
break
case 14:s=16
return A.i(n.cJ(a,b,c),$async$an)
case 16:q=e
s=1
break
case 15:k=n.d
if(k!=null)k.$0()
throw A.a(new A.l5(m.b))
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
return A.r($async$an,r)},
cJ(a,b,c){return this.be(new A.i_(this,a,b,c),t.N)},
iM(a,b){return this.cJ(a,b,null)},
cI(){var s,r,q=this,p=q.w
for(;;){if(!(!p.gu(0)&&q.f<4))break
s=Date.now()
r=q.r
s=A.fb(0-r.b,s-r.a).a
if(s<4e4){A.aT(new A.aD(4e4-s),q.giK())
return}++q.f
q.r=new A.O(Date.now(),0,!1)
p.fm().bS()}},
be(a,b){return this.j8(a,b,b)},
j8(a,b,c){var s=0,r=A.t(c),q,p=2,o=[],n=[],m=this,l
var $async$be=A.u(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:l=new A.C($.x,t.D)
m.w.bz(new A.aA(l,t.h))
m.cI()
s=3
return A.i(l,$async$be)
case 3:p=4
s=7
return A.i(a.$0(),$async$be)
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
m.cI()
s=n.pop()
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$be,r)},
iN(a,b,c){var s,r=new A.C($.x,t.cK),q=new A.aA(r,t.ei),p=new v.G.XMLHttpRequest()
p.open(a,b)
p.timeout=3e4
p.setRequestHeader("Accept","application/json")
s=this.b
if(s!=null)p.setRequestHeader("Authorization","Bearer "+s)
s=c!=null
if(s)p.setRequestHeader("Content-Type","application/json")
p.onload=A.aJ(new A.hX(p,b,q))
p.onerror=A.aJ(new A.hY(b,q))
p.ontimeout=A.aJ(new A.hZ(b,q))
if(s)p.send(B.e.aq(c,null))
else p.send()
return r},
hp(){var s,r=this.e
if(r!=null)return r.a
r=new A.C($.x,t.ek)
s=new A.aA(r,t.co)
this.e=s
new A.hW(this,s).$0()
return r},
aI(a){return this.fJ(a)},
fJ(a){var s=0,r=A.t(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$aI=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.B
if(i==null)i=$.B=new A.S(A.c([],t.P))
i.ap("API Request: GET "+j,null,null,null)
p=4
s=7
return A.i(n.e7("GET",j),$async$aI)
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
l=A.aL(h)
i=$.d7()
i.a.ar("GET request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$aI,r)},
av(a,b){return this.kz(a,b)},
ky(a){return this.av(a,null)},
kz(a,b){var s=0,r=A.t(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$av=A.u(function(c,d){if(c===1){o.push(d)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.B
if(i==null)i=$.B=new A.S(A.c([],t.P))
i.ap("API Request: POST "+j,null,null,null)
p=4
s=7
return A.i(n.an("POST",j,b),$async$av)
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
l=A.aL(h)
i=$.d7()
i.a.ar("POST request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$av,r)},
c3(a,b){return this.kF(a,b)},
kF(a,b){var s=0,r=A.t(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$c3=A.u(function(c,d){if(c===1){o.push(d)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.B
if(i==null)i=$.B=new A.S(A.c([],t.P))
i.ap("API Request: PUT "+j,null,null,null)
p=4
s=7
return A.i(n.an("PUT",j,b),$async$c3)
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
l=A.aL(h)
i=$.d7()
i.a.ar("PUT request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$c3,r)},
bU(a){return this.jN(a)},
jN(a){var s=0,r=A.t(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$bU=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.B
if(i==null)i=$.B=new A.S(A.c([],t.P))
i.ap("API Request: DELETE "+j,null,null,null)
p=4
s=7
return A.i(n.e7("DELETE",j),$async$bU)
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
l=A.aL(h)
i=$.d7()
i.a.ar("DELETE request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bU,r)},
aj(a){return this.fK(a)},
fK(a){var s=0,r=A.t(t.a),q,p=this,o,n
var $async$aj=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:o=t.a
n=B.e
s=3
return A.i(p.aI(a),$async$aj)
case 3:q=o.a(n.X(c,null))
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$aj,r)},
bm(a,b){return this.kA(a,b)},
kA(a,b){var s=0,r=A.t(t.a),q,p=this,o,n,m
var $async$bm=A.u(function(c,d){if(c===1)return A.p(d,r)
for(;;)switch(s){case 0:n=t.a
m=B.e
s=3
return A.i(p.av(a,b),$async$bm)
case 3:o=n.a(m.X(d,null))
if(typeof o.h(0,"token")=="string"&&typeof o.h(0,"refresh_token")=="string"){p.fh(A.aH(o.h(0,"token")),A.aH(o.h(0,"refresh_token")))
if(t.f.b(o.h(0,"user")))v.G.window.localStorage.setItem("current_user",B.e.aq(o.h(0,"user"),null))}q=o
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$bm,r)},
c4(a,b){return this.kG(a,b)},
kG(a,b){var s=0,r=A.t(t.a),q,p=this,o,n
var $async$c4=A.u(function(c,d){if(c===1)return A.p(d,r)
for(;;)switch(s){case 0:o=t.a
n=B.e
s=3
return A.i(p.c3(a,b),$async$c4)
case 3:q=o.a(n.X(d,null))
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$c4,r)}}
A.i_.prototype={
$0(){var s=this
return s.a.iN(s.b,s.c,s.d)},
$S:93}
A.hX.prototype={
$1(a){var s,r=this.a,q=r.status,p=$.B
if(p==null)p=$.B=new A.S(A.c([],t.P))
p.ap("API Response: "+this.b+" (status: "+A.d(q)+")",null,null,null)
p=q>=200&&q<300
s=this.c
if(p)s.aE(r.responseText)
else s.bg(new A.hh(q,r.responseText))},
$S:4}
A.hY.prototype={
$1(a){var s=$.B
if(s==null)s=$.B=new A.S(A.c([],t.P))
s.ap("API Response: "+this.a+" (status: 500)","Network request failed entirely",null,null)
this.b.bg(new A.ec("Network error occurred on target endpoint context"))},
$S:4}
A.hZ.prototype={
$1(a){var s=$.B
if(s==null)s=$.B=new A.S(A.c([],t.P))
s.ap("API Response: "+this.a+" (status: 0)","Request timed out",null,null)
this.b.bg(new A.ec("Request timed out \u2014 please try again."))},
$S:4}
A.hW.prototype={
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
return A.i(e.iM("POST",b),$async$$0)
case 13:h=a5
e.b=i
g=a.a(B.e.X(h,null))
e.fh(A.aI(J.a2(g,"token")),A.aI(J.a2(g,"refresh_token")))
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
e.eO()
c.aE(!1)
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
kv(){var s
try{v.G.window.localStorage.removeItem("ui_logs")}catch(s){}},
j5(a){var s,r,q,p
try{s=v.G.window.localStorage
r=s.getItem("ui_logs")
q=r!=null?t.j.a(B.e.X(r,null)):[]
J.eR(q,a)
if(J.aa(q)>1000)J.pE(q,0,J.aa(q)-1000)
s.setItem("ui_logs",B.e.aq(q,null))}catch(p){}},
$iq2:1}
A.nN.prototype={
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
A.nL.prototype={
$1(a){var s,r,q,p=this,o=p.a.querySelector(".trellis-member-row-value")
if(o!=null){s=a.h(0,"role")
A.au(o,J.A(s==null?"member":s))}s=a.h(0,"name")
A.rN(p.b,J.A(s==null?"":s))
s=a.h(0,"email")
A.rN(p.c,J.A(s==null?"":s))
s=p.d.ownerDocument
s=s==null?null:s.activeElement
r=p.e
if(!J.k(s,r)){s=a.h(0,"bio")
q=J.A(s==null?"":s)
if(!J.k(r.value,q))r.value=q}},
$S:2}
A.nM.prototype={
$1(a){return this.fH(a)},
fH(a1){var s=0,r=A.t(t.H),q,p=2,o=[],n=[],m=this,l,k,j,i,h,g,f,e,d,c,b,a,a0
var $async$$1=A.u(function(a2,a3){if(a2===1){o.push(a3)
s=p}for(;;)switch(s){case 0:a=m.a
a.disabled=!0
e=m.b
e.textContent=""
p=4
d=m.c
l=d.gaV()
if(l==null){d=A.az("no api client")
throw A.a(d)}k=A.j(t.N,t.z)
j=J.ow(m.d.value)
i=J.ow(m.e.value)
c=m.f
h=c.value
g=J.ow(m.r.value)
if(J.aa(j)!==0)J.d9(k,"name",j)
if(J.aa(i)!==0)J.d9(k,"email",i)
if(J.aa(h)!==0)J.d9(k,"password",h)
if(J.aa(g)!==0)J.d9(k,"bio",g)
if(k.a===0){e.textContent="Nothing to update."
n=[1]
s=5
break}s=7
return A.i(l.c4("/auth/profile",k),$async$$1)
case 7:c.value=""
e.textContent="Saved."
s=8
return A.i(d.c6("profile"),$async$$1)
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
A.k4.prototype={
S(){return"LoginRenderMode."+this.b}}
A.n7.prototype={
$1(a){a.preventDefault()
this.a.remove()},
$S:1}
A.n8.prototype={
$1(a){var s=this.a
if(J.k(a.target,s))s.remove()},
$S:1}
A.mw.prototype={
$1(a){var s=this.a
if(s.readOnly)s.readOnly=!1},
$S:4}
A.mI.prototype={
$1(a){a.preventDefault()
A.na(this.a,this.b,"register")},
$S:1}
A.mJ.prototype={
$1(a){a.preventDefault()
A.na(this.a,this.b,"magic")},
$S:1}
A.mK.prototype={
$1(a){var s=this
a.preventDefault()
A.wj(s.a.value,s.b.value,s.c,s.d,s.e)},
$S:1}
A.mL.prototype={
$1(a){a.preventDefault()
A.na(this.a,this.b,"login")},
$S:1}
A.mM.prototype={
$1(a){var s=this
a.preventDefault()
A.wk(s.a.value,s.b,s.c,s.d,s.e)},
$S:1}
A.mN.prototype={
$1(a){a.preventDefault()
A.na(this.a,this.b,"login")},
$S:1}
A.mO.prototype={
$1(a){var s=this
a.preventDefault()
A.wl(s.a.value,s.b.value,s.c.value,s.d.value,s.e,s.f,s.r)},
$S:1}
A.mR.prototype={
$1(a){var s,r,q,p=null,o="refresh_token",n=t.a.a(B.e.X(a,p))
if(n.h(0,"token")!=null){s=v.G
r=s.window.localStorage
r.setItem("auth_token",A.aH(n.h(0,"token")))
if(n.h(0,o)!=null)r.setItem("refresh_token",A.aH(n.h(0,o)))
r.setItem("current_user",B.e.aq(n.h(0,"user"),p))
q=$.B;(q==null?$.B=new A.S(A.c([],t.P)):q).aY("User action: login_success",p,p,p)
if(!this.a)s.document.getElementById("login-modal").remove()
s.window.location.href=A.ri()}else{this.b.disabled=!1
s=this.c
q=A.aI(n.h(0,"message"))
if(q==null)q="Login failed"
s.textContent=q
s.style.display="block"}},
$S:21}
A.mS.prototype={
$1(a){var s,r
this.a.disabled=!1
s=this.b
s.textContent=A.p8(a,"An error occurred. Please try again.")
s.style.display="block"
s=A.d(a)
r=$.B
if(r==null)r=$.B=new A.S(A.c([],t.P))
r.ar("Login failed: "+s,null,null,null)},
$S:10}
A.mT.prototype={
$1(a){var s,r,q,p,o=null
this.a.disabled=!1
s=A.aI(t.a.a(B.e.X(a,o)).h(0,"dev_url"))
r=s!=null&&s.length!==0
q=this.b
if(r){q.textContent="No mail transport configured \u2014 dev sign-in link: "
p=v.G.document.createElement("a")
p.href=s
p.textContent="Sign in"
q.appendChild(p)}else q.textContent="Check your email \u2014 the sign-in link works once and expires in 15 minutes."
q.style.display="block"
r=$.B;(r==null?$.B=new A.S(A.c([],t.P)):r).aY("User action: magic_link_sent",o,o,o)},
$S:21}
A.mU.prototype={
$1(a){var s,r
this.a.disabled=!1
s=this.b
s.textContent=A.p8(a,"An error occurred. Please try again.")
s.style.display="block"
s=A.d(a)
r=$.B
if(r==null)r=$.B=new A.S(A.c([],t.P))
r.ar("Magic-link request failed: "+s,null,null,null)},
$S:10}
A.mV.prototype={
$1(a){var s,r,q,p=null,o="refresh_token",n=t.a.a(B.e.X(a,p))
if(n.h(0,"token")!=null){s=v.G
r=s.window.localStorage
r.setItem("auth_token",A.aH(n.h(0,"token")))
if(n.h(0,o)!=null)r.setItem("refresh_token",A.aH(n.h(0,o)))
r.setItem("current_user",B.e.aq(n.h(0,"user"),p))
q=$.B;(q==null?$.B=new A.S(A.c([],t.P)):q).aY("User action: register_success",p,p,p)
if(!this.a)s.document.getElementById("login-modal").remove()
s.window.location.href=A.ri()}else{s=this.b
q=A.aI(n.h(0,"message"))
if(q==null)q="Registration failed"
s.textContent=q
s.style.display="block"
this.c.disabled=!1}},
$S:21}
A.mW.prototype={
$1(a){var s,r=this.a
r.textContent=A.p8(a,"An error occurred. Please try again.")
r.style.display="block"
this.b.disabled=!1
r=A.d(a)
s=$.B
if(s==null)s=$.B=new A.S(A.c([],t.P))
s.ar("Registration failed: "+r,null,null,null)},
$S:10}
A.nR.prototype={
$1(a){var s,r,q,p,o=t.g.a(a.h(0,"appointments"))
if(o==null)o=B.n
s=this.a
s.aA(o,new A.nO(),new A.nP(),new A.nQ())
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
A.nO.prototype={
$1(a){var s=a.h(0,"id")
return A.d(s==null?"":s)},
$S:3}
A.nP.prototype={
$1(a){var s,r,q=a.h(0,"starts_at")
q=A.d(q==null?"":q)
s=a.h(0,"status")
s=A.d(s==null?"":s)
r=a.h(0,"intake_status")
return q+"|"+s+"|"+A.d(r==null?"":r)},
$S:3}
A.nQ.prototype={
$2(a,b){var s=a.querySelector(".trellis-member-row-value")
if(s!=null)A.au(s,A.rb(b))},
$S:9}
A.nU.prototype={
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
A.o0.prototype={
$2(a,b){var s=this.a.a
s===$&&A.I()
s.f.l(0,a,b)},
$S:99}
A.nV.prototype={
$1(a){var s=a.h(0,"name")
A.au(this.a,"Welcome back, "+A.d(s==null?"member":s)+".")},
$S:2}
A.nW.prototype={
$1(a){var s=a.h(0,"unread")
A.au(this.a,A.d(s==null?0:s))},
$S:2}
A.nX.prototype={
$1(a){var s=a.h(0,"total")
A.au(this.a,A.d(s==null?0:s))},
$S:2}
A.nY.prototype={
$1(a){var s,r=t.g.a(a.h(0,"appointments"))
if(r==null)r=B.n
s=J.tI(r,new A.nS())
A.au(this.a,""+new A.aU(s,new A.nT(),s.$ti.i("aU<f.E>")).gk(0))},
$S:2}
A.nS.prototype={
$1(a){var s
if(t.f.b(a)){s=a.h(0,"starts_at")
s=J.tw(s==null?"":s,"")}else s=!1
return s},
$S:24}
A.nT.prototype={
$1(a){var s=A.aI(t.f.a(a).h(0,"starts_at"))
return A.wr(s==null?"":s)},
$S:24}
A.nZ.prototype={
$1(a){var s=t.g.a(a.h(0,"orders"))
A.au(this.a,""+J.aa(s==null?B.n:s))},
$S:2}
A.o_.prototype={
$1(a){var s=t.gw.a(a.h(0,"member")),r=A.aI(s==null?null:s.h(0,"role")),q=a.h(0,"role_rank"),p=A.hG(q==null?0:q)
if(r==null)q=p>0?"member":"stranger"
else q=r
A.au(this.a,q)},
$S:2}
A.o4.prototype={
$1(a){var s,r=t.g.a(a.h(0,"conversations"))
if(r==null)r=B.n
s=this.a
s.aA(r,new A.o1(),new A.o2(),new A.o3())
this.b.hidden=s.c.a>0},
$S:2}
A.o1.prototype={
$1(a){var s=a.h(0,"id")
return A.d(s==null?"":s)},
$S:3}
A.o2.prototype={
$1(a){var s,r=a.h(0,"last_message_at")
r=A.d(r==null?"":r)
s=a.h(0,"unread_count")
return r+"|"+A.d(s==null?0:s)},
$S:3}
A.o3.prototype={
$2(a,b){var s,r,q=a.querySelector(".trellis-member-row-value")
if(q!=null)A.au(q,A.rc(b))
s=a.classList
r=b.h(0,"unread_count")
s.toggle("is-unread",A.hG(r==null?0:r)>0)},
$S:9}
A.o8.prototype={
$1(a){var s,r,q=t.g.a(a.h(0,"data"))
if(q==null)q=B.n
s=this.a
s.aA(q,new A.o5(),new A.o6(),new A.o7())
s=s.c
this.b.hidden=s.a>0
if(s.a!==0){s=a.h(0,"unread")
r=J.k(s==null?0:s,0)}else r=!0
this.c.hidden=r},
$S:2}
A.o5.prototype={
$1(a){var s=a.h(0,"id")
return A.d(s==null?"":s)},
$S:3}
A.o6.prototype={
$1(a){var s,r=a.h(0,"read_at")
r=A.d(r==null?"":r)
s=a.h(0,"title")
if(s==null)s=a.h(0,"body")
return r+"|"+A.d(s==null?"":s)},
$S:3}
A.o7.prototype={
$2(a,b){var s=a.querySelector(".trellis-member-row-value")
if(s!=null)A.au(s,A.re(b))
a.classList.toggle("is-unread",b.h(0,"read_at")==null)},
$S:9}
A.o9.prototype={
$1(a){return this.fI(a)},
fI(a){var s=0,r=A.t(t.H),q,p=2,o=[],n=this,m,l,k,j
var $async$$1=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:p=4
l=n.a
m=l.gaV()
if(m==null){s=1
break}s=7
return A.i(m.bm("/notifications/read-all",B.z),$async$$1)
case 7:s=8
return A.i(l.c6("notifications"),$async$$1)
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
A.mB.prototype={
$1(a){return this.fF(a)},
fF(a){var s=0,r=A.t(t.H),q,p=2,o=[],n=this,m,l,k
var $async$$1=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:p=4
m=n.a
if(m==null){s=1
break}s=7
return A.i(m.bm("/notifications/"+n.b+"/read",B.z),$async$$1)
case 7:s=8
return A.i($.aC().c6("notifications"),$async$$1)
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
A.od.prototype={
$1(a){var s,r=t.g.a(a.h(0,"orders"))
if(r==null)r=B.n
s=this.a
s.aA(r,new A.oa(),new A.ob(),new A.oc())
s=s.c.a===0?"No orders.":""
this.b.textContent=s},
$S:2}
A.oa.prototype={
$1(a){var s=a.h(0,"id")
return A.d(s==null?"":s)},
$S:3}
A.ob.prototype={
$1(a){var s,r,q=a.h(0,"status")
q=A.d(q==null?"":q)
s=a.h(0,"total_cents")
if(s==null)s=a.h(0,"total")
s=A.d(s==null?"":s)
r=a.h(0,"created_at")
if(r==null)r=a.h(0,"created")
return q+"|"+s+"|"+A.d(r==null?"":r)},
$S:3}
A.oc.prototype={
$2(a,b){var s=a.querySelector(".trellis-member-row-value")
if(s!=null)A.au(s,A.ra(b))},
$S:9}
A.bb.prototype={
aA(a,b,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=t.N,c=A.dz(d)
for(s=J.ai(a),r=e.d,q=e.c,p=t.z,o=t.f,n=e.b,m=e.a,l=null;s.m();){k=s.gn()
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
a1.$2(g,j)}l=g}q.a6(0,new A.ka(e,c))},
gk(a){return this.c.a}}
A.ka.prototype={
$2(a,b){if(this.b.t(0,a))return!1
b.remove()
this.a.d.C(0,a)
return!0},
$S:101}
A.oh.prototype={
$1(a){var s,r=t.g.a(a.h(0,"sessions"))
if(r==null)r=B.n
s=this.a
s.aA(r,new A.oe(),new A.of(),new A.og())
s=s.c.a===0?"No active sessions.":""
this.b.textContent=s},
$S:2}
A.oe.prototype={
$1(a){var s=a.h(0,"id")
return A.d(s==null?"":s)},
$S:3}
A.of.prototype={
$1(a){var s,r=a.h(0,"last_used_at")
r=A.d(r==null?"":r)
s=a.h(0,"current")
return r+"|"+A.d(s==null?!1:s)},
$S:3}
A.og.prototype={
$2(a,b){var s=a.querySelector(".trellis-member-row-value")
if(s!=null)A.au(s,A.rd(b))
a.classList.toggle("is-current",J.k(b.h(0,"current"),!0))},
$S:9}
A.mA.prototype={
$1(a){return this.fE(a)},
fE(a){var s=0,r=A.t(t.H),q,p=2,o=[],n=this,m,l,k,j,i
var $async$$1=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:j=n.a
j.disabled=!0
p=4
l=$.aC()
m=l.gaV()
if(m==null){s=1
break}s=7
return A.i(m.bU("/domicile/sessions/"+n.b),$async$$1)
case 7:s=8
return A.i(l.c6("sessions"),$async$$1)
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
A.oo.prototype={
$1(a){var s,r,q,p,o,n=t.g,m=n.a(a.h(0,"provisioned"))
if(m==null)m=B.n
s=this.a
s.aA(m,new A.oi(),new A.oj(),new A.ok())
r=n.a(a.h(0,"requests"))
if(r==null)r=B.n
n=this.b
n.aA(r,new A.ol(),new A.om(),new A.on())
q=a.h(0,"control")
p=J.A(q==null?"":q)
o=A.c([],t.s)
if(s.c.a===0&&n.c.a===0)o.push("No sites yet.")
if(p==="not_linked")o.push("Control account not linked.")
this.c.textContent=B.c.ag(o," ")},
$S:2}
A.oi.prototype={
$1(a){var s=a.h(0,"domain")
return A.d(s==null?"":s)},
$S:3}
A.oj.prototype={
$1(a){var s=a.h(0,"domain")
return A.d(s==null?"":s)},
$S:3}
A.ok.prototype={
$2(a,b){var s,r,q=a.querySelector(".trellis-member-row-value")
if(q!=null){s=b.h(0,"domain")
A.au(q,"Live \u2014 "+A.d(s==null?"":s))}r=a.querySelector("a.trellis-member-row-link")
if(r!=null){s=b.h(0,"domain")
r.href="https://"+A.d(s==null?"":s)}},
$S:9}
A.ol.prototype={
$1(a){var s=a.h(0,"id")
if(s==null)s=a.h(0,"domain")
return A.d(s==null?"":s)},
$S:3}
A.om.prototype={
$1(a){var s,r=a.h(0,"status")
r=A.d(r==null?"":r)
s=a.h(0,"domain")
return r+"|"+A.d(s==null?"":s)},
$S:3}
A.on.prototype={
$2(a,b){var s=a.querySelector(".trellis-member-row-value")
if(s!=null)A.au(s,A.rk(b))},
$S:9}
A.op.prototype={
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
A.aS.prototype={}
A.e2.prototype={
dd(){return A.a9(["v",this.a,"html",this.b,"source",this.c],t.N,t.z)}}
A.kT.prototype={
aH(a){return this.k5(a)},
k5(a){var s=0,r=A.t(t.U),q,p=this,o
var $async$aH=A.u(function(b,c){if(b===1)return A.p(c,r)
for(;;)switch(s){case 0:o=A.uY(a)
if(o!=null){p.iq(a,o)
q=new A.aS(o.b)
s=1
break}q=p.bC(a)
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$aH,r)},
bn(a,b){return this.kN(a,b)},
kN(a,b){var s=0,r=A.t(t.dk),q,p=this,o
var $async$bn=A.u(function(c,d){if(c===1)return A.p(d,r)
for(;;)switch(s){case 0:s=3
return A.i(p.aH(a),$async$bn)
case 3:o=d.a
if(o==null||o.length===0){q=null
s=1
break}q=new A.hr(o).bo(new A.bo(b,null))
s=1
break
case 1:return A.q(q,r)}})
return A.r($async$bn,r)},
bC(a){return this.hR(a)},
hR(a){var s=0,r=A.t(t.U),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f
var $async$bC=A.u(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:p=4
j=n.a
j===$&&A.I()
s=7
return A.i(j.aj("/templates/"+a),$async$bC)
case 7:m=c
l=J.a2(m,"html")
if(typeof l=="string"&&l.length!==0){j=J.a2(m,"source")
i=j==null?null:J.A(j)
k=i==null?"server":i
j=J.a2(m,"v")
j=j==null?null:J.A(j)
if(j==null)j=""
A.oQ(a,j,l,k)
q=new A.aS(l)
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
case 6:g=B.bt.h(0,a)
if(g==null)g=$.uZ.h(0,a)
if(g!=null){A.oQ(a,"",g,"bundled")
q=new A.aS(g)
s=1
break}q=B.bR
s=1
break
case 1:return A.q(q,r)
case 2:return A.p(o.at(-1),r)}})
return A.r($async$bC,r)},
iq(a,b){var s=$.qj.h(0,a)
if(s!=null&&new A.O(Date.now(),0,!1).aG(s).a<3e7)return
$.qj.l(0,a,new A.O(Date.now(),0,!1))
new A.kU(this,a,b).$0()}}
A.kU.prototype={
$0(){var s=0,r=A.t(t.b),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f
var $async$$0=A.u(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:p=4
j=n.a.a
j===$&&A.I()
i=n.b
s=7
return A.i(j.aj("/templates/"+i),$async$$0)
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
A.oA.prototype={}
A.eb.prototype={$ibC:1}
A.lC.prototype={
$1(a){return this.a.$1(a)},
$S:1}
A.nC.prototype={
$0(){return A.xy()},
$S:0}
A.nB.prototype={
$0(){},
$S:0};(function aliases(){var s=A.dP.prototype
s.h0=s.aZ
s=A.f6.prototype
s.ds=s.D
s=A.bv.prototype
s.fZ=s.O
s=J.bx.prototype
s.h_=s.j
s=A.cd.prototype
s.h1=s.b6
s=A.y.prototype
s.dt=s.U
s=A.df.prototype
s.fY=s.kb
s=A.es.prototype
s.h2=s.D})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_1,q=hunkHelpers._instance_0u,p=hunkHelpers._instance_1u,o=hunkHelpers._instance_2u,n=hunkHelpers._static_0
s(A,"we","x8",102)
r(A,"wd","wF",13)
q(A.eS.prototype,"gcL","j9",0)
q(A.f_.prototype,"gfb","kt",0)
p(A.fx.prototype,"giu","iv",28)
var m
q(m=A.fg.prototype,"gbV","O",0)
p(m,"gkk","kl",100)
p(m,"gel","iZ",40)
p(m,"gjf","jg",12)
p(m,"gja","jb",12)
p(m,"gjh","ji",12)
p(A.h8.prototype,"giA","iB",7)
p(A.fA.prototype,"ghf","hg",31)
p(A.cj.prototype,"ghd","he",47)
p(A.h0.prototype,"gi6","i7",7)
p(A.fM.prototype,"gjT","jU",7)
o(m=A.f0.prototype,"gkw","kx",48)
q(m,"ghI","hJ",0)
q(m,"giy","iz",0)
p(m=A.dP.prototype,"giC","iD",7)
p(m,"giE","iF",7)
p(m=A.fo.prototype,"ghi","hj",7)
p(m,"ge1","i3",1)
p(A.fk.prototype,"giG","iH",1)
p(A.f8.prototype,"gis","it",1)
p(A.fi.prototype,"gjS","eX",14)
q(m=A.bv.prototype,"gbV","O",0)
p(m,"gi0","i1",57)
q(A.cw.prototype,"gbV","O",0)
p(A.aE.prototype,"geR","A",58)
r(A,"x2","v5",22)
r(A,"x3","v6",22)
r(A,"x4","v7",22)
n(A,"rt","wR",0)
s(A,"x6","wH",17)
n(A,"x5","wG",0)
o(A.C.prototype,"ghu","hv",17)
q(A.cT.prototype,"giw","ix",0)
r(A,"xc","wb",33)
q(A.ef.prototype,"gjx","D",0)
r(A,"xd","v3",38)
p(A.fa.prototype,"ghP","bB",91)
q(A.bu.prototype,"giK","cI",0)
s(A,"x0","xS",5)
s(A,"xB","xU",5)
r(A,"xA","vX",8)
s(A,"xC","xV",5)
s(A,"xE","xW",5)
r(A,"xD","vY",8)
s(A,"xG","xX",5)
r(A,"xF","vZ",8)
s(A,"xI","xY",5)
r(A,"xH","w_",8)
s(A,"xK","xZ",5)
r(A,"xJ","w0",8)
s(A,"xN","y_",5)
r(A,"xM","wP",8)
r(A,"xL","wK",8)
s(A,"xO","y0",5)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.n,null)
q(A.n,[A.eS,A.i0,A.bU,A.i7,A.kJ,A.cc,A.dW,A.c_,A.iE,A.dP,A.kQ,A.dd,A.f3,A.f7,A.ku,A.cQ,A.fS,A.dV,A.lB,A.jp,A.iX,A.fn,A.jz,A.jy,A.jx,A.f9,A.dh,A.cf,A.f,A.cx,A.c0,A.dp,A.J,A.da,A.fx,A.aZ,A.jR,A.f4,A.kn,A.dM,A.kh,A.i6,A.fA,A.cj,A.h0,A.fM,A.fc,A.kA,A.kp,A.f0,A.kr,A.fz,A.lp,A.mt,A.b2,A.cS,A.cV,A.lN,A.kq,A.oN,A.kv,A.hU,A.dj,A.je,A.jf,A.kF,A.kE,A.ha,A.kb,A.ko,A.jE,A.jF,A.iH,A.kX,A.fo,A.eV,A.f6,A.f8,A.j_,A.iL,A.fl,A.fi,A.jw,A.lg,A.bv,A.h2,A.oC,J.H,A.dQ,J.cr,A.eY,A.F,A.y,A.kH,A.b1,A.cD,A.h4,A.fU,A.fd,A.h5,A.dl,A.fY,A.cW,A.cu,A.bH,A.bg,A.l_,A.kj,A.dk,A.ep,A.k1,A.cA,A.cB,A.fy,A.fu,A.eh,A.li,A.dS,A.me,A.lx,A.hA,A.aQ,A.he,A.ev,A.mg,A.dC,A.eu,A.e_,A.hy,A.ae,A.cM,A.bn,A.cd,A.e5,A.bG,A.C,A.h7,A.hb,A.lz,A.hm,A.cT,A.hv,A.mv,A.hg,A.lX,A.cU,A.hl,A.hz,A.dE,A.hk,A.fV,A.f1,A.df,A.ln,A.it,A.eZ,A.hs,A.lV,A.ly,A.mf,A.hB,A.eE,A.O,A.aD,A.fK,A.dR,A.ec,A.b_,A.R,A.E,A.hx,A.a_,A.eC,A.l6,A.ht,A.bA,A.ki,A.lQ,A.fe,A.hu,A.ce,A.iC,A.fI,A.aq,A.cC,A.cP,A.cb,A.cI,A.i9,A.is,A.kW,A.j2,A.S,A.kC,A.ib,A.ig,A.iT,A.fa,A.kI,A.cL,A.k3,A.dD,A.bo,A.ck,A.eq,A.hr,A.l5,A.bu,A.hh,A.h3,A.bb,A.aS,A.e2,A.kT,A.oA,A.eb])
q(A.bU,[A.iF,A.i5,A.i1,A.i2,A.i3,A.mF,A.kM,A.iv,A.iw,A.iy,A.iY,A.j0,A.nJ,A.j1,A.lA,A.iZ,A.iG,A.nb,A.nk,A.nl,A.nm,A.nj,A.jo,A.jq,A.jn,A.iM,A.n_,A.n0,A.n1,A.n2,A.n3,A.n4,A.n5,A.n6,A.jN,A.jO,A.jP,A.jQ,A.jX,A.k0,A.jd,A.j9,A.jc,A.ja,A.ls,A.lr,A.lt,A.k8,A.lc,A.ld,A.le,A.lf,A.kB,A.lq,A.mu,A.m_,A.m2,A.m3,A.m4,A.m5,A.m6,A.m7,A.ky,A.jg,A.iW,A.kd,A.kY,A.iJ,A.lw,A.iA,A.kS,A.jH,A.ns,A.nu,A.mh,A.lk,A.lj,A.my,A.mi,A.mj,A.ju,A.lL,A.kO,A.md,A.mc,A.lP,A.k5,A.lT,A.iQ,A.iR,A.nz,A.nH,A.nI,A.jL,A.nf,A.j3,A.j4,A.j5,A.j6,A.im,A.io,A.ik,A.ir,A.iU,A.mY,A.hX,A.hY,A.hZ,A.nN,A.nL,A.nM,A.n7,A.n8,A.mw,A.mI,A.mJ,A.mK,A.mL,A.mM,A.mN,A.mO,A.mR,A.mS,A.mT,A.mU,A.mV,A.mW,A.nR,A.nO,A.nP,A.nV,A.nW,A.nX,A.nY,A.nS,A.nT,A.nZ,A.o_,A.o4,A.o1,A.o2,A.o8,A.o5,A.o6,A.o9,A.mB,A.od,A.oa,A.ob,A.oh,A.oe,A.of,A.mA,A.oo,A.oi,A.oj,A.ol,A.om,A.op,A.lC])
q(A.iF,[A.i4,A.kK,A.kL,A.ix,A.kg,A.km,A.nx,A.jr,A.mE,A.jY,A.jZ,A.k_,A.jT,A.jU,A.jV,A.k9,A.m0,A.m1,A.lO,A.kw,A.kx,A.jj,A.ji,A.jh,A.ke,A.mX,A.lh,A.nF,A.ll,A.lm,A.ml,A.mk,A.js,A.lD,A.lH,A.lG,A.lF,A.lE,A.lK,A.lJ,A.lI,A.kP,A.lu,A.lY,A.mb,A.n9,A.mq,A.mp,A.iD,A.ng,A.ic,A.ii,A.ih,A.i_,A.hW,A.kU,A.nC,A.nB])
r(A.iu,A.dP)
r(A.f_,A.kQ)
q(A.f_,[A.cs,A.ct])
q(A.dd,[A.c8,A.ca])
q(A.ku,[A.kf,A.kl])
q(A.cQ,[A.c7,A.c9])
q(A.dV,[A.fH,A.fJ])
q(A.lB,[A.bQ,A.bX,A.eU,A.ds,A.dx,A.jM,A.b6,A.h1,A.dY,A.be,A.bz,A.dN,A.eW,A.dc,A.bd,A.kD,A.k4])
r(A.ff,A.iX)
q(A.iG,[A.nh,A.nw,A.iO,A.iN,A.jW,A.jS,A.jb,A.iK,A.iB,A.nt,A.mz,A.nd,A.jv,A.lM,A.ma,A.k2,A.k6,A.lW,A.l8,A.l7,A.nD,A.j7,A.ip,A.iq,A.ij,A.il,A.nQ,A.nU,A.o0,A.o3,A.o7,A.oc,A.ka,A.og,A.ok,A.on])
q(A.f,[A.e9,A.bF,A.l,A.ba,A.aU,A.bi,A.dZ,A.ci,A.h6,A.hw,A.cY])
q(A.J,[A.ap,A.bw,A.bl,A.fv,A.fX,A.fT,A.hd,A.dw,A.eT,A.aO,A.dX,A.fW,A.bj,A.f5])
q(A.ap,[A.fj,A.dm,A.dn])
r(A.fg,A.kn)
r(A.h8,A.i6)
r(A.hD,A.lp)
r(A.lZ,A.hD)
q(A.kE,[A.iV,A.kc])
r(A.iS,A.ha)
q(A.iS,[A.kG,A.fm,A.kz])
q(A.fm,[A.jA,A.hV,A.jk])
q(A.f6,[A.iI,A.fk])
q(A.bv,[A.hc,A.cw])
q(J.H,[J.ft,J.dt,J.dv,J.c3,J.c4,J.cz,J.c2])
q(J.dv,[J.bx,J.m,A.cF,A.dI])
q(J.bx,[J.fL,J.bD,J.ag])
r(J.fs,A.dQ)
r(J.jG,J.m)
q(J.cz,[J.cy,J.du])
q(A.bF,[A.bR,A.eG])
r(A.ea,A.bR)
r(A.e3,A.eG)
r(A.bS,A.e3)
q(A.F,[A.bT,A.aE,A.ed,A.hi])
r(A.cO,A.y)
r(A.bV,A.cO)
q(A.l,[A.a4,A.bZ,A.U,A.b9,A.dy,A.ch,A.eg])
q(A.a4,[A.dT,A.aj,A.dA,A.hj])
r(A.bY,A.ba)
r(A.cv,A.bi)
q(A.cW,[A.hn,A.ho,A.hp])
q(A.hn,[A.bq,A.hq,A.br])
r(A.em,A.ho)
r(A.en,A.hp)
q(A.cu,[A.af,A.dq])
q(A.bg,[A.de,A.eo])
q(A.de,[A.bW,A.dr])
r(A.dL,A.bl)
q(A.kS,[A.kN,A.db])
r(A.c5,A.aE)
r(A.cE,A.cF)
q(A.dI,[A.dG,A.cG])
q(A.cG,[A.ei,A.ek])
r(A.ej,A.ei)
r(A.dH,A.ej)
r(A.el,A.ek)
r(A.ay,A.el)
q(A.dH,[A.fB,A.fC])
q(A.ay,[A.fD,A.fE,A.fF,A.dJ,A.fG,A.dK,A.bc])
r(A.ew,A.hd)
r(A.er,A.cM)
r(A.e6,A.er)
r(A.P,A.e6)
r(A.e7,A.bn)
r(A.cR,A.e7)
q(A.cd,[A.et,A.e0])
r(A.aA,A.e5)
r(A.e8,A.hb)
r(A.m9,A.mv)
r(A.ee,A.ed)
r(A.bp,A.eo)
r(A.eB,A.dE)
r(A.bE,A.eB)
r(A.es,A.fV)
r(A.ef,A.es)
q(A.f1,[A.id,A.j8,A.jI])
q(A.df,[A.ie,A.hf,A.jK,A.jJ,A.lb,A.la])
q(A.it,[A.lo,A.lv,A.hC])
r(A.mo,A.lo)
r(A.fw,A.dw)
r(A.lS,A.eZ)
r(A.lU,A.lV)
r(A.l9,A.j8)
r(A.hE,A.hB)
r(A.mr,A.hE)
q(A.aO,[A.cK,A.fp])
r(A.h9,A.eC)
q(A.fI,[A.cH,A.bh])
q(A.ck,[A.bI,A.eF,A.cX])
s(A.ha,A.iH)
s(A.hD,A.mt)
s(A.cO,A.fY)
s(A.eG,A.y)
s(A.ei,A.y)
s(A.ej,A.dl)
s(A.ek,A.y)
s(A.el,A.dl)
s(A.eB,A.hz)
s(A.hE,A.fV)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{e:"int",L:"double",rF:"num",b:"String",D:"bool",E:"Null",v:"List",n:"Object",z:"Map",h:"JSObject"},mangledNames:{},types:["~()","~(h)","~(z<b,@>)","b(z<b,@>)","E(h)","h(cL,pP?)","D(aZ)","~(e)","h(z<b,@>)","~(h,z<b,@>)","E(@)","G<~>(h)","~(D)","~(eX?)","h?(e)","G<E>()","h(n?)","~(n,aR)","G<~>()","E()","~(@)","E(b)","~(~())","~(b,@)","D(@)","v<h>()","h([h?])","E(n,aR)","D(aq)","G<h>([h?])","~(v<h>,h)","~(b)","aq()","@(@)","@(b)","~(n?,n?)","@()","e(b?)","b(b)","cV()","~(b6)","E(n?)","h()","e(h)","cc?(b7,b,b)","c7()","cj()","~(ag)","~(h,v<cb>)","~({allowPlatformDefault:D})","cS()","G<bA>(b,z<b,b>)","E(ag,ag)","D(oP)","~(L)","ug?()","G<+(b,ap?)>()","~(bh?)","D(n?)","ct(ca)","@(@,b)","E(~)","R<e,b>(R<b,b>)","c9()","E(~())","~(n?)","b(n?)","E(@,aR)","~(e,@)","G<h>()","~(@,@)","cs(c8)","e()","~(e,D(aZ))","z<b,b>(z<b,b>,b)","0&(b,e?)","n?(n?)","cx(@)","b(e)","G<~>([h?])","E(@,@)","D(b)","D(e,e)","E(m<n?>,h)","~(b,b)","D(b,v<h>)","D(h)","D(h,b)","b7(n?)","E(aS)","~(kZ)","G<z<b,@>>(bB<b>)","D(e)","G<b>()","h(b,b{hint:b,type:b})","b?(b)","~(v<n?>)","~(bc)","h(b,b)","~(b,~(z<b,@>))","~(cP)","D(b,h)","b(b,b)","c0(@)","ce()","O()"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"2;":(a,b)=>c=>c instanceof A.bq&&a.b(c.a)&&b.b(c.b),"2;at,met":(a,b)=>c=>c instanceof A.hq&&a.b(c.a)&&b.b(c.b),"2;nodes,stop":(a,b)=>c=>c instanceof A.br&&a.b(c.a)&&b.b(c.b),"3;data,event,timeStamp":(a,b,c)=>d=>d instanceof A.em&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"4;queue,started,target,timer":a=>b=>b instanceof A.en&&A.xP(a,b.a)}}
A.vv(v.typeUniverse,JSON.parse('{"ag":"bx","fL":"bx","bD":"bx","yo":"cF","cs":{"oJ":[]},"ct":{"oK":[]},"c8":{"dd":["h"]},"ca":{"dd":["h"]},"tU":{"tV":[]},"c7":{"cQ":[]},"c9":{"cQ":[]},"ap":{"J":[]},"fH":{"dV":["oJ","c8"]},"fJ":{"dV":["oK","ca"]},"fn":{"pV":[]},"e9":{"f":["1"],"f.E":"1"},"fj":{"ap":[],"J":[]},"dm":{"ap":[],"J":[]},"dn":{"ap":[],"J":[]},"hc":{"bv":[]},"cw":{"bv":[]},"m":{"v":["1"],"l":["1"],"H":[],"h":[],"f":["1"]},"ft":{"H":[],"D":[],"K":[]},"dt":{"H":[],"E":[],"K":[]},"dv":{"H":[],"h":[]},"bx":{"H":[],"h":[]},"c3":{"H":[]},"c4":{"H":[]},"fs":{"dQ":[]},"jG":{"m":["1"],"v":["1"],"l":["1"],"H":[],"h":[],"f":["1"]},"cz":{"L":[],"H":[]},"cy":{"L":[],"e":[],"H":[],"K":[]},"du":{"L":[],"H":[],"K":[]},"c2":{"b":[],"H":[],"K":[]},"bF":{"f":["2"]},"bR":{"bF":["1","2"],"f":["2"],"f.E":"2"},"ea":{"bR":["1","2"],"bF":["1","2"],"l":["2"],"f":["2"],"f.E":"2"},"e3":{"y":["2"],"v":["2"],"bF":["1","2"],"l":["2"],"f":["2"]},"bS":{"e3":["1","2"],"y":["2"],"v":["2"],"bF":["1","2"],"l":["2"],"f":["2"],"y.E":"2","f.E":"2"},"bT":{"F":["3","4"],"z":["3","4"],"F.V":"4","F.K":"3"},"bw":{"J":[]},"bV":{"y":["e"],"v":["e"],"l":["e"],"f":["e"],"y.E":"e"},"l":{"f":["1"]},"a4":{"l":["1"],"f":["1"]},"dT":{"a4":["1"],"l":["1"],"f":["1"],"f.E":"1","a4.E":"1"},"ba":{"f":["2"],"f.E":"2"},"bY":{"ba":["1","2"],"l":["2"],"f":["2"],"f.E":"2"},"aj":{"a4":["2"],"l":["2"],"f":["2"],"f.E":"2","a4.E":"2"},"aU":{"f":["1"],"f.E":"1"},"bi":{"f":["1"],"f.E":"1"},"cv":{"bi":["1"],"l":["1"],"f":["1"],"f.E":"1"},"bZ":{"l":["1"],"f":["1"],"f.E":"1"},"dZ":{"f":["1"],"f.E":"1"},"cO":{"y":["1"],"v":["1"],"l":["1"],"f":["1"]},"cu":{"z":["1","2"]},"af":{"cu":["1","2"],"z":["1","2"]},"ci":{"f":["1"],"f.E":"1"},"dq":{"cu":["1","2"],"z":["1","2"]},"de":{"bg":["1"],"bB":["1"],"l":["1"],"f":["1"]},"bW":{"bg":["1"],"bB":["1"],"l":["1"],"f":["1"]},"dr":{"bg":["1"],"bB":["1"],"l":["1"],"f":["1"]},"dL":{"bl":[],"J":[]},"fv":{"J":[]},"fX":{"J":[]},"ep":{"aR":[]},"fT":{"J":[]},"aE":{"F":["1","2"],"z":["1","2"],"F.V":"2","F.K":"1"},"U":{"l":["1"],"f":["1"],"f.E":"1"},"b9":{"l":["1"],"f":["1"],"f.E":"1"},"dy":{"l":["R<1,2>"],"f":["R<1,2>"],"f.E":"R<1,2>"},"c5":{"aE":["1","2"],"F":["1","2"],"z":["1","2"],"F.V":"2","F.K":"1"},"eh":{"fQ":[],"dF":[]},"h6":{"f":["fQ"],"f.E":"fQ"},"dS":{"dF":[]},"hw":{"f":["dF"],"f.E":"dF"},"bc":{"ay":[],"l4":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"H":[],"h":[],"f":["e"],"K":[],"y.E":"e"},"cF":{"H":[],"h":[],"b7":[],"K":[]},"cE":{"H":[],"h":[],"b7":[],"K":[]},"dI":{"H":[],"h":[]},"hA":{"b7":[]},"dG":{"eX":[],"H":[],"h":[],"K":[]},"cG":{"ax":["1"],"H":[],"h":[]},"dH":{"y":["L"],"v":["L"],"ax":["L"],"l":["L"],"H":[],"h":[],"f":["L"]},"ay":{"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"H":[],"h":[],"f":["e"]},"fB":{"jl":[],"y":["L"],"v":["L"],"ax":["L"],"l":["L"],"H":[],"h":[],"f":["L"],"K":[],"y.E":"L"},"fC":{"jm":[],"y":["L"],"v":["L"],"ax":["L"],"l":["L"],"H":[],"h":[],"f":["L"],"K":[],"y.E":"L"},"fD":{"ay":[],"jB":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"H":[],"h":[],"f":["e"],"K":[],"y.E":"e"},"fE":{"ay":[],"jC":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"H":[],"h":[],"f":["e"],"K":[],"y.E":"e"},"fF":{"ay":[],"jD":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"H":[],"h":[],"f":["e"],"K":[],"y.E":"e"},"dJ":{"ay":[],"l1":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"H":[],"h":[],"f":["e"],"K":[],"y.E":"e"},"fG":{"ay":[],"l2":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"H":[],"h":[],"f":["e"],"K":[],"y.E":"e"},"dK":{"ay":[],"l3":[],"y":["e"],"v":["e"],"ax":["e"],"l":["e"],"H":[],"h":[],"f":["e"],"K":[],"y.E":"e"},"ev":{"qp":[]},"hd":{"J":[]},"ew":{"bl":[],"J":[]},"bn":{"bC":["1"]},"eu":{"kZ":[]},"e_":{"f2":["1"]},"cY":{"f":["1"],"f.E":"1"},"ae":{"J":[]},"P":{"cM":["1"]},"cR":{"bn":["1"],"bC":["1"]},"et":{"cd":["1"]},"e0":{"cd":["1"]},"e5":{"f2":["1"]},"aA":{"e5":["1"],"f2":["1"]},"C":{"G":["1"]},"e6":{"cM":["1"]},"e7":{"bn":["1"],"bC":["1"]},"er":{"cM":["1"]},"cT":{"bC":["1"]},"ed":{"F":["1","2"],"z":["1","2"]},"ee":{"ed":["1","2"],"F":["1","2"],"z":["1","2"],"F.V":"2","F.K":"1"},"ch":{"l":["1"],"f":["1"],"f.E":"1"},"bp":{"bg":["1"],"bB":["1"],"l":["1"],"f":["1"]},"y":{"v":["1"],"l":["1"],"f":["1"]},"F":{"z":["1","2"]},"eg":{"l":["2"],"f":["2"],"f.E":"2"},"dE":{"z":["1","2"]},"bE":{"z":["1","2"]},"dA":{"a4":["1"],"l":["1"],"f":["1"],"f.E":"1","a4.E":"1"},"bg":{"bB":["1"],"l":["1"],"f":["1"]},"eo":{"bg":["1"],"bB":["1"],"l":["1"],"f":["1"]},"hi":{"F":["b","@"],"z":["b","@"],"F.V":"@","F.K":"b"},"hj":{"a4":["b"],"l":["b"],"f":["b"],"f.E":"b","a4.E":"b"},"dw":{"J":[]},"fw":{"J":[]},"v":{"l":["1"],"f":["1"]},"fQ":{"dF":[]},"bB":{"l":["1"],"f":["1"]},"eT":{"J":[]},"bl":{"J":[]},"aO":{"J":[]},"cK":{"J":[]},"fp":{"J":[]},"dX":{"J":[]},"fW":{"J":[]},"bj":{"J":[]},"f5":{"J":[]},"fK":{"J":[]},"dR":{"J":[]},"hx":{"aR":[]},"eC":{"fZ":[]},"ht":{"fZ":[]},"h9":{"fZ":[]},"jD":{"v":["e"],"l":["e"],"f":["e"]},"l4":{"v":["e"],"l":["e"],"f":["e"]},"l3":{"v":["e"],"l":["e"],"f":["e"]},"jB":{"v":["e"],"l":["e"],"f":["e"]},"l1":{"v":["e"],"l":["e"],"f":["e"]},"jC":{"v":["e"],"l":["e"],"f":["e"]},"l2":{"v":["e"],"l":["e"],"f":["e"]},"jl":{"v":["L"],"l":["L"],"f":["L"]},"jm":{"v":["L"],"l":["L"],"f":["L"]},"bI":{"ck":[]},"eF":{"ck":[]},"cX":{"ck":[]},"h3":{"q2":[]},"eb":{"bC":["1"]}}'))
A.vu(v.typeUniverse,JSON.parse('{"h4":1,"fU":1,"fd":1,"dl":1,"fY":1,"cO":1,"eG":2,"de":1,"cA":1,"cB":1,"cG":1,"bC":1,"bn":1,"hy":1,"e6":1,"e7":1,"er":1,"hb":1,"e8":1,"hm":1,"cT":1,"hv":1,"hz":2,"dE":2,"eo":1,"eB":2,"eZ":1,"f1":2,"df":2,"hf":3,"es":1,"eb":1}'))
var u={f:"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\u03f6\x00\u0404\u03f4 \u03f4\u03f6\u01f6\u01f6\u03f6\u03fc\u01f4\u03ff\u03ff\u0584\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u05d4\u01f4\x00\u01f4\x00\u0504\u05c4\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u0400\x00\u0400\u0200\u03f7\u0200\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u0200\u0200\u0200\u03f7\x00",n:"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",o:"Cannot fire new event. Controller is already firing an event",c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",g:"There was a problem trying to load FontManifest.json"}
var t=(function rtii(){var s=A.a7
return{J:s("bu"),en:s("S"),x:s("da"),A:s("b7"),fd:s("eX"),e8:s("bV"),u:s("f2<~>"),w:s("af<b,b>"),v:s("af<b,e>"),M:s("bW<b>"),bR:s("f7<uQ>"),Q:s("l<@>"),gT:s("yf"),R:s("bv"),C:s("J"),h4:s("jl"),gN:s("jm"),c2:s("cx"),Y:s("c_"),gd:s("c0"),_:s("ap"),dY:s("dp"),b8:s("yk"),aQ:s("G<bA>"),d:s("pV"),dQ:s("jB"),an:s("jC"),gj:s("jD"),c0:s("H"),hf:s("f<@>"),dq:s("m<y7>"),e:s("m<tV>"),V:s("m<f9>"),cd:s("m<ff>"),gb:s("m<c0>"),gp:s("m<G<c_>>"),c8:s("m<G<+(b,ap?)>>"),g5:s("m<G<aS>>"),fG:s("m<G<~>>"),O:s("m<h>"),bA:s("m<ag>"),cR:s("m<fz>"),o:s("m<cC>"),P:s("m<q2>"),gE:s("m<z<b,b>>"),c7:s("m<z<b,@>>"),G:s("m<n>"),bl:s("m<oJ>"),cO:s("m<oK>"),I:s("m<cb>"),do:s("m<+(b,dW)>"),cE:s("m<+data,event,timeStamp(v<cb>,h,aD)>"),ew:s("m<cc>"),eH:s("m<uQ>"),E:s("m<yv>"),q:s("m<oP>"),au:s("m<bC<~>>"),s:s("m<b>"),d6:s("m<dW>"),r:s("m<ck>"),F:s("m<@>"),t:s("m<e>"),Z:s("m<e?>"),c:s("m<~()>"),bx:s("m<~(b6)>"),eb:s("m<~(ds)>"),T:s("dt"),m:s("h"),L:s("ag"),aU:s("ax<@>"),B:s("ym"),l:s("v<h>"),fO:s("v<z<b,@>>"),j:s("v<@>"),a9:s("R<e,b>"),ck:s("z<b,b>"),a:s("z<b,@>"),g6:s("z<b,e>"),f:s("z<@,@>"),cs:s("aj<b,@>"),dT:s("c7"),k:s("cE"),eB:s("ay"),bm:s("bc"),b:s("E"),K:s("n"),bn:s("c9"),f1:s("yp"),fp:s("yt"),fl:s("yu"),bQ:s("+()"),e7:s("+(b,ap?)"),cz:s("fQ"),fF:s("oP"),cJ:s("bA"),gm:s("aR"),N:s("b"),U:s("aS"),p:s("kZ"),dm:s("K"),eK:s("bl"),h7:s("l1"),bv:s("l2"),go:s("l3"),gc:s("l4"),ak:s("bD"),dw:s("bE<b,b>"),dD:s("fZ"),bG:s("yJ"),gO:s("dZ<tU>"),ei:s("aA<b>"),co:s("aA<D>"),h:s("aA<~>"),hd:s("cS"),cl:s("cf<h>"),dO:s("e9<h>"),cK:s("C<b>"),ek:s("C<D>"),eI:s("C<@>"),fJ:s("C<e>"),D:s("C<~>"),hg:s("ee<n?,n?>"),al:s("yN"),cm:s("hs<n?>"),ah:s("hu"),y:s("D"),i:s("L"),z:s("@"),bI:s("@(n)"),W:s("@(n,aR)"),S:s("e"),c3:s("cw?"),gX:s("ap?"),bH:s("G<E>?"),bX:s("h?"),g:s("v<@>?"),c9:s("z<b,@>?"),gw:s("z<@,@>?"),X:s("n?"),ev:s("bh?"),dk:s("b?"),fQ:s("D?"),cD:s("L?"),h6:s("e?"),cg:s("rF?"),n:s("rF"),H:s("~"),ge:s("~()"),fE:s("~(h,h)"),af:s("~(z<b,@>)"),d5:s("~(n)"),da:s("~(n,aR)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.aH=J.H.prototype
B.c=J.m.prototype
B.b=J.cy.prototype
B.d=J.cz.prototype
B.a=J.c2.prototype
B.aI=J.ag.prototype
B.aJ=J.dv.prototype
B.a4=A.dG.prototype
B.bx=A.dJ.prototype
B.k=A.bc.prototype
B.a7=J.fL.prototype
B.L=J.bD.prototype
B.af=new A.b6(0,"detached")
B.v=new A.b6(1,"resumed")
B.ag=new A.b6(2,"inactive")
B.ah=new A.b6(3,"hidden")
B.ai=new A.eU(0,"polite")
B.N=new A.eU(1,"assertive")
B.O=new A.eV(1,1)
B.aj=new A.eW(0,"dark")
B.P=new A.eW(1,"light")
B.w=new A.dc(0,"blink")
B.p=new A.dc(1,"webkit")
B.t=new A.dc(2,"firefox")
B.c7=new A.ie()
B.ak=new A.id()
B.al=new A.fd()
B.am=new A.fe()
B.Q=new A.fe()
B.u=new A.jE()
B.R=new A.jF()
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

B.e=new A.jI()
B.f=new A.n()
B.at=new A.fK()
B.c8=new A.kr()
B.i=new A.kH()
B.au=new A.kW()
B.l=new A.l9()
B.C=new A.lb()
B.av=new A.h2()
B.U=new A.lz()
B.aw=new A.lQ()
B.h=new A.m9()
B.x=new A.hx()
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
B.a_=new A.jJ(null)
B.aK=new A.jK(null)
B.m=new A.dx(0,"down")
B.c9=new A.jM(0,"keyboard")
B.aL=new A.aq(B.m,0,0,null,!1)
B.j=new A.dx(1,"up")
B.aM=new A.dx(2,"repeat")
B.aN=s(["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"],t.s)
B.bp=new A.cC("en",null,"US")
B.bf=s([B.bp],t.o)
B.bk=s(["Mon","Tue","Wed","Thu","Fri","Sat","Sun"],t.s)
B.ax=new A.bQ(0,"auto")
B.ay=new A.bQ(1,"full")
B.az=new A.bQ(2,"chromium")
B.bl=s([B.ax,B.ay,B.az,B.V],A.a7("m<bQ>"))
B.a0=s([],t.s)
B.bn=s([],t.r)
B.bm=s([],t.t)
B.n=s([],t.F)
B.bo=s(["pointerdown","pointermove","pointerleave","pointerup","pointercancel","touchstart","touchend","touchmove","touchcancel","mousedown","mousemove","mouseleave","mouseup","wheel"],t.s)
B.a1=new A.k4(0,"modal")
B.bC={in:0,iw:1,ji:2,jw:3,mo:4,aam:5,adp:6,aue:7,ayx:8,bgm:9,bjd:10,ccq:11,cjr:12,cka:13,cmk:14,coy:15,cqu:16,drh:17,drw:18,gav:19,gfx:20,ggn:21,gti:22,guv:23,hrr:24,ibi:25,ilw:26,jeg:27,kgc:28,kgh:29,koj:30,krm:31,ktr:32,kvs:33,kwq:34,kxe:35,kzj:36,kzt:37,lii:38,lmm:39,meg:40,mst:41,mwj:42,myt:43,nad:44,ncp:45,nnx:46,nts:47,oun:48,pcr:49,pmc:50,pmu:51,ppa:52,ppr:53,pry:54,puz:55,sca:56,skk:57,tdu:58,thc:59,thx:60,tie:61,tkk:62,tlw:63,tmp:64,tne:65,tnf:66,tsf:67,uok:68,xba:69,xia:70,xkh:71,xsj:72,ybd:73,yma:74,ymt:75,yos:76,yuu:77}
B.bq=new A.af(B.bC,["id","he","yi","jv","ro","aas","dz","ktz","nun","bcg","drl","rki","mom","cmr","xch","pij","quh","khk","prs","dev","vaj","gvr","nyc","duz","jal","opa","gal","oyb","tdf","kml","kwv","bmf","dtp","gdj","yam","tvd","dtp","dtp","raq","rmx","cir","mry","vaj","mry","xny","kdz","ngv","pij","vaj","adx","huw","phr","bfy","lcq","prt","pub","hle","oyb","dtp","tpo","oyb","ras","twm","weo","tyj","kak","prs","taj","ema","cax","acn","waw","suj","rki","lrr","mtm","zom","yug"],t.w)
B.bB={Abort:0,Again:1,AltLeft:2,AltRight:3,ArrowDown:4,ArrowLeft:5,ArrowRight:6,ArrowUp:7,AudioVolumeDown:8,AudioVolumeMute:9,AudioVolumeUp:10,Backquote:11,Backslash:12,Backspace:13,BracketLeft:14,BracketRight:15,BrightnessDown:16,BrightnessUp:17,BrowserBack:18,BrowserFavorites:19,BrowserForward:20,BrowserHome:21,BrowserRefresh:22,BrowserSearch:23,BrowserStop:24,CapsLock:25,Comma:26,ContextMenu:27,ControlLeft:28,ControlRight:29,Convert:30,Copy:31,Cut:32,Delete:33,Digit0:34,Digit1:35,Digit2:36,Digit3:37,Digit4:38,Digit5:39,Digit6:40,Digit7:41,Digit8:42,Digit9:43,DisplayToggleIntExt:44,Eject:45,End:46,Enter:47,Equal:48,Esc:49,Escape:50,F1:51,F10:52,F11:53,F12:54,F13:55,F14:56,F15:57,F16:58,F17:59,F18:60,F19:61,F2:62,F20:63,F21:64,F22:65,F23:66,F24:67,F3:68,F4:69,F5:70,F6:71,F7:72,F8:73,F9:74,Find:75,Fn:76,FnLock:77,GameButton1:78,GameButton10:79,GameButton11:80,GameButton12:81,GameButton13:82,GameButton14:83,GameButton15:84,GameButton16:85,GameButton2:86,GameButton3:87,GameButton4:88,GameButton5:89,GameButton6:90,GameButton7:91,GameButton8:92,GameButton9:93,GameButtonA:94,GameButtonB:95,GameButtonC:96,GameButtonLeft1:97,GameButtonLeft2:98,GameButtonMode:99,GameButtonRight1:100,GameButtonRight2:101,GameButtonSelect:102,GameButtonStart:103,GameButtonThumbLeft:104,GameButtonThumbRight:105,GameButtonX:106,GameButtonY:107,GameButtonZ:108,Help:109,Home:110,Hyper:111,Insert:112,IntlBackslash:113,IntlRo:114,IntlYen:115,KanaMode:116,KeyA:117,KeyB:118,KeyC:119,KeyD:120,KeyE:121,KeyF:122,KeyG:123,KeyH:124,KeyI:125,KeyJ:126,KeyK:127,KeyL:128,KeyM:129,KeyN:130,KeyO:131,KeyP:132,KeyQ:133,KeyR:134,KeyS:135,KeyT:136,KeyU:137,KeyV:138,KeyW:139,KeyX:140,KeyY:141,KeyZ:142,KeyboardLayoutSelect:143,Lang1:144,Lang2:145,Lang3:146,Lang4:147,Lang5:148,LaunchApp1:149,LaunchApp2:150,LaunchAssistant:151,LaunchControlPanel:152,LaunchMail:153,LaunchScreenSaver:154,MailForward:155,MailReply:156,MailSend:157,MediaFastForward:158,MediaPause:159,MediaPlay:160,MediaPlayPause:161,MediaRecord:162,MediaRewind:163,MediaSelect:164,MediaStop:165,MediaTrackNext:166,MediaTrackPrevious:167,MetaLeft:168,MetaRight:169,MicrophoneMuteToggle:170,Minus:171,NonConvert:172,NumLock:173,Numpad0:174,Numpad1:175,Numpad2:176,Numpad3:177,Numpad4:178,Numpad5:179,Numpad6:180,Numpad7:181,Numpad8:182,Numpad9:183,NumpadAdd:184,NumpadBackspace:185,NumpadClear:186,NumpadClearEntry:187,NumpadComma:188,NumpadDecimal:189,NumpadDivide:190,NumpadEnter:191,NumpadEqual:192,NumpadMemoryAdd:193,NumpadMemoryClear:194,NumpadMemoryRecall:195,NumpadMemoryStore:196,NumpadMemorySubtract:197,NumpadMultiply:198,NumpadParenLeft:199,NumpadParenRight:200,NumpadSubtract:201,Open:202,PageDown:203,PageUp:204,Paste:205,Pause:206,Period:207,Power:208,PrintScreen:209,PrivacyScreenToggle:210,Props:211,Quote:212,Resume:213,ScrollLock:214,Select:215,SelectTask:216,Semicolon:217,ShiftLeft:218,ShiftRight:219,ShowAllWindows:220,Slash:221,Sleep:222,Space:223,Super:224,Suspend:225,Tab:226,Turbo:227,Undo:228,WakeUp:229,ZoomToggle:230}
B.br=new A.af(B.bB,[458907,458873,458978,458982,458833,458832,458831,458834,458881,458879,458880,458805,458801,458794,458799,458800,786544,786543,786980,786986,786981,786979,786983,786977,786982,458809,458806,458853,458976,458980,458890,458876,458875,458828,458791,458782,458783,458784,458785,458786,458787,458788,458789,458790,65717,786616,458829,458792,458798,458793,458793,458810,458819,458820,458821,458856,458857,458858,458859,458860,458861,458862,458811,458863,458864,458865,458866,458867,458812,458813,458814,458815,458816,458817,458818,458878,18,19,392961,392970,392971,392972,392973,392974,392975,392976,392962,392963,392964,392965,392966,392967,392968,392969,392977,392978,392979,392980,392981,392982,392983,392984,392985,392986,392987,392988,392989,392990,392991,458869,458826,16,458825,458852,458887,458889,458888,458756,458757,458758,458759,458760,458761,458762,458763,458764,458765,458766,458767,458768,458769,458770,458771,458772,458773,458774,458775,458776,458777,458778,458779,458780,458781,787101,458896,458897,458898,458899,458900,786836,786834,786891,786847,786826,786865,787083,787081,787084,786611,786609,786608,786637,786610,786612,786819,786615,786613,786614,458979,458983,24,458797,458891,458835,458850,458841,458842,458843,458844,458845,458846,458847,458848,458849,458839,458939,458968,458969,458885,458851,458836,458840,458855,458963,458962,458961,458960,458964,458837,458934,458935,458838,458868,458830,458827,458877,458824,458807,458854,458822,23,458915,458804,21,458823,458871,786850,458803,458977,458981,787103,458808,65666,458796,17,20,458795,22,458874,65667,786994],t.v)
B.bA={AVRInput:0,AVRPower:1,Accel:2,Accept:3,Again:4,AllCandidates:5,Alphanumeric:6,AltGraph:7,AppSwitch:8,ArrowDown:9,ArrowLeft:10,ArrowRight:11,ArrowUp:12,Attn:13,AudioBalanceLeft:14,AudioBalanceRight:15,AudioBassBoostDown:16,AudioBassBoostToggle:17,AudioBassBoostUp:18,AudioFaderFront:19,AudioFaderRear:20,AudioSurroundModeNext:21,AudioTrebleDown:22,AudioTrebleUp:23,AudioVolumeDown:24,AudioVolumeMute:25,AudioVolumeUp:26,Backspace:27,BrightnessDown:28,BrightnessUp:29,BrowserBack:30,BrowserFavorites:31,BrowserForward:32,BrowserHome:33,BrowserRefresh:34,BrowserSearch:35,BrowserStop:36,Call:37,Camera:38,CameraFocus:39,Cancel:40,CapsLock:41,ChannelDown:42,ChannelUp:43,Clear:44,Close:45,ClosedCaptionToggle:46,CodeInput:47,ColorF0Red:48,ColorF1Green:49,ColorF2Yellow:50,ColorF3Blue:51,ColorF4Grey:52,ColorF5Brown:53,Compose:54,ContextMenu:55,Convert:56,Copy:57,CrSel:58,Cut:59,DVR:60,Delete:61,Dimmer:62,DisplaySwap:63,Eisu:64,Eject:65,End:66,EndCall:67,Enter:68,EraseEof:69,Esc:70,Escape:71,ExSel:72,Execute:73,Exit:74,F1:75,F10:76,F11:77,F12:78,F13:79,F14:80,F15:81,F16:82,F17:83,F18:84,F19:85,F2:86,F20:87,F21:88,F22:89,F23:90,F24:91,F3:92,F4:93,F5:94,F6:95,F7:96,F8:97,F9:98,FavoriteClear0:99,FavoriteClear1:100,FavoriteClear2:101,FavoriteClear3:102,FavoriteRecall0:103,FavoriteRecall1:104,FavoriteRecall2:105,FavoriteRecall3:106,FavoriteStore0:107,FavoriteStore1:108,FavoriteStore2:109,FavoriteStore3:110,FinalMode:111,Find:112,Fn:113,FnLock:114,GoBack:115,GoHome:116,GroupFirst:117,GroupLast:118,GroupNext:119,GroupPrevious:120,Guide:121,GuideNextDay:122,GuidePreviousDay:123,HangulMode:124,HanjaMode:125,Hankaku:126,HeadsetHook:127,Help:128,Hibernate:129,Hiragana:130,HiraganaKatakana:131,Home:132,Hyper:133,Info:134,Insert:135,InstantReplay:136,JunjaMode:137,KanaMode:138,KanjiMode:139,Katakana:140,Key11:141,Key12:142,LastNumberRedial:143,LaunchApplication1:144,LaunchApplication2:145,LaunchAssistant:146,LaunchCalendar:147,LaunchContacts:148,LaunchControlPanel:149,LaunchMail:150,LaunchMediaPlayer:151,LaunchMusicPlayer:152,LaunchPhone:153,LaunchScreenSaver:154,LaunchSpreadsheet:155,LaunchWebBrowser:156,LaunchWebCam:157,LaunchWordProcessor:158,Link:159,ListProgram:160,LiveContent:161,Lock:162,LogOff:163,MailForward:164,MailReply:165,MailSend:166,MannerMode:167,MediaApps:168,MediaAudioTrack:169,MediaClose:170,MediaFastForward:171,MediaLast:172,MediaPause:173,MediaPlay:174,MediaPlayPause:175,MediaRecord:176,MediaRewind:177,MediaSkip:178,MediaSkipBackward:179,MediaSkipForward:180,MediaStepBackward:181,MediaStepForward:182,MediaStop:183,MediaTopMenu:184,MediaTrackNext:185,MediaTrackPrevious:186,MicrophoneToggle:187,MicrophoneVolumeDown:188,MicrophoneVolumeMute:189,MicrophoneVolumeUp:190,ModeChange:191,NavigateIn:192,NavigateNext:193,NavigateOut:194,NavigatePrevious:195,New:196,NextCandidate:197,NextFavoriteChannel:198,NextUserProfile:199,NonConvert:200,Notification:201,NumLock:202,OnDemand:203,Open:204,PageDown:205,PageUp:206,Pairing:207,Paste:208,Pause:209,PinPDown:210,PinPMove:211,PinPToggle:212,PinPUp:213,Play:214,PlaySpeedDown:215,PlaySpeedReset:216,PlaySpeedUp:217,Power:218,PowerOff:219,PreviousCandidate:220,Print:221,PrintScreen:222,Process:223,Props:224,RandomToggle:225,RcLowBattery:226,RecordSpeedNext:227,Redo:228,RfBypass:229,Romaji:230,STBInput:231,STBPower:232,Save:233,ScanChannelsToggle:234,ScreenModeNext:235,ScrollLock:236,Select:237,Settings:238,ShiftLevel5:239,SingleCandidate:240,Soft1:241,Soft2:242,Soft3:243,Soft4:244,Soft5:245,Soft6:246,Soft7:247,Soft8:248,SpeechCorrectionList:249,SpeechInputToggle:250,SpellCheck:251,SplitScreenToggle:252,Standby:253,Subtitle:254,Super:255,Symbol:256,SymbolLock:257,TV:258,TV3DMode:259,TVAntennaCable:260,TVAudioDescription:261,TVAudioDescriptionMixDown:262,TVAudioDescriptionMixUp:263,TVContentsMenu:264,TVDataService:265,TVInput:266,TVInputComponent1:267,TVInputComponent2:268,TVInputComposite1:269,TVInputComposite2:270,TVInputHDMI1:271,TVInputHDMI2:272,TVInputHDMI3:273,TVInputHDMI4:274,TVInputVGA1:275,TVMediaContext:276,TVNetwork:277,TVNumberEntry:278,TVPower:279,TVRadioService:280,TVSatellite:281,TVSatelliteBS:282,TVSatelliteCS:283,TVSatelliteToggle:284,TVTerrestrialAnalog:285,TVTerrestrialDigital:286,TVTimer:287,Tab:288,Teletext:289,Undo:290,Unidentified:291,VideoModeNext:292,VoiceDial:293,WakeUp:294,Wink:295,Zenkaku:296,ZenkakuHankaku:297,ZoomIn:298,ZoomOut:299,ZoomToggle:300}
B.bs=new A.af(B.bA,[4294970632,4294970633,4294967553,4294968577,4294968578,4294969089,4294969090,4294967555,4294971393,4294968065,4294968066,4294968067,4294968068,4294968579,4294970625,4294970626,4294970627,4294970882,4294970628,4294970629,4294970630,4294970631,4294970884,4294970885,4294969871,4294969873,4294969872,4294967304,4294968833,4294968834,4294970369,4294970370,4294970371,4294970372,4294970373,4294970374,4294970375,4294971394,4294968835,4294971395,4294968580,4294967556,4294970634,4294970635,4294968321,4294969857,4294970642,4294969091,4294970636,4294970637,4294970638,4294970639,4294970640,4294970641,4294969092,4294968581,4294969093,4294968322,4294968323,4294968324,4294970703,4294967423,4294970643,4294970644,4294969108,4294968836,4294968069,4294971396,4294967309,4294968325,4294967323,4294967323,4294968326,4294968582,4294970645,4294969345,4294969354,4294969355,4294969356,4294969357,4294969358,4294969359,4294969360,4294969361,4294969362,4294969363,4294969346,4294969364,4294969365,4294969366,4294969367,4294969368,4294969347,4294969348,4294969349,4294969350,4294969351,4294969352,4294969353,4294970646,4294970647,4294970648,4294970649,4294970650,4294970651,4294970652,4294970653,4294970654,4294970655,4294970656,4294970657,4294969094,4294968583,4294967558,4294967559,4294971397,4294971398,4294969095,4294969096,4294969097,4294969098,4294970658,4294970659,4294970660,4294969105,4294969106,4294969109,4294971399,4294968584,4294968841,4294969110,4294969111,4294968070,4294967560,4294970661,4294968327,4294970662,4294969107,4294969112,4294969113,4294969114,4294971905,4294971906,4294971400,4294970118,4294970113,4294970126,4294970114,4294970124,4294970127,4294970115,4294970116,4294970117,4294970125,4294970119,4294970120,4294970121,4294970122,4294970123,4294970663,4294970664,4294970665,4294970666,4294968837,4294969858,4294969859,4294969860,4294971402,4294970667,4294970704,4294970715,4294970668,4294970669,4294970670,4294970671,4294969861,4294970672,4294970673,4294970674,4294970705,4294970706,4294970707,4294970708,4294969863,4294970709,4294969864,4294969865,4294970886,4294970887,4294970889,4294970888,4294969099,4294970710,4294970711,4294970712,4294970713,4294969866,4294969100,4294970675,4294970676,4294969101,4294971401,4294967562,4294970677,4294969867,4294968071,4294968072,4294970714,4294968328,4294968585,4294970678,4294970679,4294970680,4294970681,4294968586,4294970682,4294970683,4294970684,4294968838,4294968839,4294969102,4294969868,4294968840,4294969103,4294968587,4294970685,4294970686,4294970687,4294968329,4294970688,4294969115,4294970693,4294970694,4294969869,4294970689,4294970690,4294967564,4294968588,4294970691,4294967569,4294969104,4294969601,4294969602,4294969603,4294969604,4294969605,4294969606,4294969607,4294969608,4294971137,4294971138,4294969870,4294970692,4294968842,4294970695,4294967566,4294967567,4294967568,4294970697,4294971649,4294971650,4294971651,4294971652,4294971653,4294971654,4294971655,4294970698,4294971656,4294971657,4294971658,4294971659,4294971660,4294971661,4294971662,4294971663,4294971664,4294971665,4294971666,4294971667,4294970699,4294971668,4294971669,4294971670,4294971671,4294971672,4294971673,4294971674,4294971675,4294967305,4294970696,4294968330,4294967297,4294970700,4294971403,4294968843,4294970701,4294969116,4294969117,4294968589,4294968590,4294970702],t.v)
B.bG={node_monitor:0,venues:1,client_manager:2,booking_manager:3,documents:4,music_manager:5,user_management:6,network_users:7,profile:8,commerce_admin:9,treatment_notes:10,site_configurator:11,availability_editor:12,schedule_calendar:13,timeline_manager:14,server_log_viewer:15,website_traffic_analytics:16,page_sections:17,reputation_trust:18,messages:19,digital_commons:20,remote_admin:21,diagnostics:22,workflow_board:23,asset_schedule:24,catalog_list:25,driver_ledger:26,floorplan:27,folio_view:28,gate_log:29,grant_board:30,housekeeping:31,ledger_view:32,odontogram:33,asset_library:34,release_dates:35,pencraft_board:36,order_list:37,recall_list:38,store_cart:39,node_console:40,website_requests:41,websites:42,network_stat_card:43,office_doc_form:44,office_doc_row:45,office_note_row:46,office_task_row:47,office_pick_row:48,office_pick_bind_row:49,office_order_row:50,office_slot_row:51,office_ledger_row:52,office_subscriber_row:53,office_conv_row:54,office_meeting_form:55,office_slot_input_row:56,office_event_form:57,office_shipment_form:58,office_cons_row:59,office_subscriber_form:60,office_ledger_form:61,office_venue_form:62,office_project_form:63,office_chat_msg:64,office_assembly_row:65,office_poll_card:66,office_call_panel:67,office_call_room_row:68,bulletin_post_row:69,domicile_gate:70,domicile_shell:71,domicile_app_links:72}
B.bt=new A.af(B.bG,['<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">\n  <button type="button" class="tab-button active" data-tab="nodes">Nodes</button>\n  <button type="button" class="tab-button" data-tab="summary">Summary</button>\n  <button type="button" class="tab-button" data-tab="topology">Topology</button>\n  <button type="button" class="tab-button" data-tab="histogram">Member reputation</button>\n</div>\n\n<div data-tab-pane="nodes">\n  {{#if nodes.self}}\n  <div class="content-item-meta" style="margin-bottom:8px;">\n    This host: {{nodes.self.host}} \xb7 uptime {{nodes.self.uptime_label}}\n  </div>\n  {{/if}}\n  <div style="margin-bottom:8px;">\n    <select data-set="seen" data-refresh style="padding:4px 8px;font-size:0.78rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n      <option value="all">All nodes</option>\n      <option value="online">Online only</option>\n      <option value="offline">Offline only</option>\n    </select>\n  </div>\n  {{#each nodes.nodes}}\n  <div class="content-item" style="margin-bottom:6px;">\n    <div class="content-item-title">{{display_name}}</div>\n    <div class="content-item-meta">\n      {{address}}:{{port}} \xb7 {{access_level}} \xb7 \u2605{{reputation_score}}\n      {{#if trust_label}}\xb7 trust {{trust_label}}{{/if}}\n      \xb7 {{geographic_region}}\n      \xb7 <span class="nm-status nm-status-{{status}}">{{status}}</span>\n      \xb7 seen {{last_seen_label}}\n    </div>\n  </div>\n  {{else}}\n  <div class="content-item-meta">No nodes to show for this filter.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="summary" style="display:none;">\n  <div style="display:flex;gap:12px;margin-bottom:16px;">\n    <div class="content-item" style="flex:1;text-align:center;">\n      <div style="font-size:1.6rem;font-weight:bold;">{{summary.nodes.total}}</div>\n      <div class="content-item-meta">Total nodes</div>\n    </div>\n    <div class="content-item" style="flex:1;text-align:center;">\n      <div style="font-size:1.6rem;font-weight:bold;">{{summary.nodes.active}}</div>\n      <div class="content-item-meta">Active</div>\n    </div>\n    <div class="content-item" style="flex:1;text-align:center;">\n      <div style="font-size:1.6rem;font-weight:bold;">{{summary.nodes.recently_seen_24h}}</div>\n      <div class="content-item-meta">Seen 24h</div>\n    </div>\n  </div>\n  <div style="display:flex;gap:12px;margin-bottom:16px;">\n    <div class="content-item" style="flex:1;text-align:center;">\n      <div style="font-size:1.6rem;font-weight:bold;">{{summary.trust_relationships.active}}</div>\n      <div class="content-item-meta">Active trust</div>\n    </div>\n    <div class="content-item" style="flex:1;text-align:center;">\n      <div style="font-size:1.6rem;font-weight:bold;">{{summary.trust_relationships.total}}</div>\n      <div class="content-item-meta">Total trust</div>\n    </div>\n  </div>\n  <h4>Member reputation tiers</h4>\n  <table class="data-table">\n    {{#each summary.reputation_distribution_rows}}\n    <tr><td>{{tier}}</td><td>{{count}}</td></tr>\n    {{/each}}\n  </table>\n</div>\n\n<div data-tab-pane="topology" style="display:none;">\n  <h4>Active nodes ({{topology.nodes.length}})</h4>\n  {{#each topology.nodes}}\n  <div class="content-item" style="margin-bottom:6px;">\n    <div class="content-item-title">{{label}}</div>\n    <div class="content-item-meta">{{tier}} \xb7 \u2605{{reputation}} \xb7 {{region}}</div>\n  </div>\n  {{else}}\n  <div class="content-item-meta">No active nodes.</div>\n  {{/each}}\n  <h4 style="margin-top:16px;">Trust edges ({{topology.edges.length}})</h4>\n  {{#each topology.edges}}\n  <div class="content-item" style="margin-bottom:6px;">\n    <div class="content-item-meta">{{from_label}} \u2192 {{to_label}} \xb7 trust {{weight}}</div>\n  </div>\n  {{else}}\n  <div class="content-item-meta">No active trust relationships.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="histogram" style="display:none;">\n  <p class="content-item-meta" style="margin-bottom:8px;">Network member reputation scores (users, not nodes).</p>\n  {{#each histogram.histogram_rows}}\n  <div style="display:flex;align-items:center;gap:8px;margin-bottom:6px;">\n    <span style="width:64px;font-size:0.8rem;">{{bucket}}</span>\n    <div style="flex:1;background:var(--surface-2,#eee);border-radius:3px;">\n      <div style="width:{{pct}}%;height:16px;background:var(--primary);border-radius:3px;"></div>\n    </div>\n    <span style="width:40px;text-align:right;font-size:0.8rem;">{{count}}</span>\n  </div>\n  {{else}}\n  <div class="content-item-meta">No reputation data.</div>\n  {{/each}}\n</div>\n','<input type="search" data-set="q" data-refresh\n  placeholder="Search venues\u2026"\n  style="width:100%;margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n\n<details data-form style="margin-bottom:10px;">\n  <summary style="cursor:pointer;font-size:0.85rem;">+ New venue</summary>\n  <div style="display:flex;flex-direction:column;gap:6px;margin-top:8px;">\n    <input name="name" type="text" placeholder="Name *" class="venues-input">\n    <input name="location" type="text" placeholder="Location (city, region)">\n    <input name="address" type="text" placeholder="Address">\n    <input name="notes" type="text" placeholder="Notes">\n    <input type="hidden" name="status" value="active">\n    <div>\n      <button type="button" class="trellis-btn trellis-btn-sm"\n        data-post="/admin/venues" data-collect>Create venue</button>\n    </div>\n  </div>\n</details>\n\n{{#each venues.data}}\n<div class="venues-row" style="margin-bottom:8px;">\n  <div style="display:flex;align-items:center;gap:8px;">\n    <strong>{{name}}</strong>\n    <span class="venues-status-tag" style="font-size:0.7rem;opacity:0.7;">{{status}}</span>\n  </div>\n  <div class="venues-row-meta" style="font-size:0.78rem;opacity:0.75;">\n    {{location}}{{#if location}}{{#if address}} \xb7 {{/if}}{{/if}}{{address}}\n  </div>\n  <div style="display:flex;gap:6px;margin-top:4px;">\n    {{#ifeq status active}}\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-method="PUT" data-post="/admin/venues/{{id}}"\n      data-body=\'{"status":"archived"}\'>Archive</button>\n    {{/ifeq}}\n    {{#ifeq status archived}}\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-method="PUT" data-post="/admin/venues/{{id}}"\n      data-body=\'{"status":"active"}\'>Restore</button>\n    {{/ifeq}}\n    <button type="button" class="trellis-btn trellis-btn-sm venues-delete"\n      data-method="DELETE" data-post="/admin/venues/{{id}}"\n      data-confirm="Delete this venue?">Delete</button>\n  </div>\n</div>\n{{else}}\n<p class="venues-empty" style="opacity:0.7;">No venues yet.</p>\n{{/each}}\n','<div data-detail-scope>\n  {{#if providers}}\n  <select data-set="pid" data-refresh\n    style="width:100%;margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    {{#each providers}}<option value="{{id}}">{{name}}</option>{{/each}}\n  </select>\n  {{else}}\n  <p class="client-manager-note" style="opacity:0.7;">No booking provider yet \u2014 finish setup to manage clients.</p>\n  {{/if}}\n\n  {{#each clients.clients}}\n  <div class="client-manager-row" style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <div style="flex:1;min-width:0;">\n      <div style="font-size:0.9rem;font-weight:600;">{{name}}</div>\n      <div style="font-size:0.72rem;opacity:0.65;">\n        {{appointments}} appts \xb7 last {{last_visit_label}} \xb7 next {{next_visit_label}}\n      </div>\n    </div>\n    <span style="font-size:0.7rem;padding:1px 6px;border-radius:8px;border:1px solid rgba(128,128,128,0.4);opacity:0.8;">\n      {{#ifeq intake_status submitted}}intake \u2713{{else}}{{intake_status}}{{/ifeq}}\n    </span>\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-detail="/booking/admin/intake?provider_id={{pid}}&client_user_id={{client_user_id}}">Intake</button>\n  </div>\n  {{else}}\n  {{#if providers}}<p class="client-manager-note" style="opacity:0.7;">No clients yet.</p>{{/if}}\n  {{/each}}\n\n  <div data-detail-out style="margin-top:12px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;display:none;"></div>\n</div>\n','{{#if providers}}\n<select data-set="pid" data-refresh\n  style="width:100%;margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n  {{#each providers}}<option value="{{id}}">{{name}}</option>{{/each}}\n</select>\n{{else}}\n<p class="booking-manager-note" style="opacity:0.7;">No booking provider yet \u2014 finish setup to start taking appointments.</p>\n{{/if}}\n\n{{#each appointments.appointments}}\n<div class="booking-manager-row" style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n  <div style="min-width:110px;font-size:0.85rem;">{{when_label}}</div>\n  <div style="flex:1;min-width:0;">\n    <div style="font-size:0.9rem;font-weight:600;">{{client_name}} \xb7 {{service_name}}</div>\n    <div style="font-size:0.72rem;opacity:0.65;">{{status}}{{#if intake_label}} \xb7 {{intake_label}}{{/if}}</div>\n  </div>\n  {{#ifeq status booked}}\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"confirmed"}\'>Confirm</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"completed"}\'>Complete</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"no_show"}\'>No-show</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"cancelled"}\'>Cancel</button>\n  {{/ifeq}}\n  {{#ifeq status confirmed}}\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"completed"}\'>Complete</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"no_show"}\'>No-show</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"status":"cancelled"}\'>Cancel</button>\n  {{/ifeq}}\n  {{#ifeq intake_status required}}\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"\n    data-body=\'{"intake_status":"waived"}\'>Waive intake</button>\n  {{/ifeq}}\n</div>\n{{else}}\n{{#if providers}}<p class="booking-manager-note" style="opacity:0.7;">No appointments scheduled.</p>{{/if}}\n{{/each}}\n','{{#if providers}}\n<div style="display:flex;gap:6px;margin-bottom:8px;flex-wrap:wrap;">\n  <select data-set="pid" data-refresh\n    style="flex:1;min-width:120px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    {{#each providers}}<option value="{{id}}">{{name}}</option>{{/each}}\n  </select>\n  <select data-set="cid" data-refresh\n    style="flex:1;min-width:120px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    <option value="">All clients</option>\n    {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}\n  </select>\n</div>\n\n<details style="margin-bottom:10px;">\n  <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ Upload</summary>\n  <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n    <input type="file" name="file" data-file="file" style="width:100%;margin-bottom:6px;">\n    <input type="text" name="title" placeholder="Title (defaults to filename)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n    <select name="client_user_id" style="width:100%;margin-bottom:6px;">\n      <option value="">Practice-wide (all clients)</option>\n      {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}\n    </select>\n    <label style="font-size:0.8rem;display:flex;gap:6px;align-items:center;margin-bottom:8px;">\n      <input type="checkbox" name="shared_with_client"> Share with client\n    </label>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-upload="/booking/admin/documents">Upload</button>\n  </div>\n</details>\n{{else}}\n<p class="documents-note" style="opacity:0.7;">No booking provider yet \u2014 finish setup to manage documents.</p>\n{{/if}}\n\n{{#each documents.documents}}\n<div class="documents-row" data-form style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n  <div style="flex:1;min-width:0;">\n    <div style="font-size:0.85rem;font-weight:600;">{{title}}</div>\n    <div style="font-size:0.72rem;opacity:0.65;">\n      {{filename}} \xb7 {{size_label}} \xb7 {{#if client_name}}{{client_name}}{{else}}practice-wide{{/if}}\n    </div>\n  </div>\n  <label title="Share with client" style="display:flex;align-items:center;">\n    <input type="checkbox" name="shared_with_client" {{#if shared_with_client}}checked{{/if}}>\n  </label>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="PUT" data-collect data-post="/booking/admin/documents/{{id}}">Save</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-download="/booking/documents/{{id}}/download"\n    data-download-as="{{filename}}">Download</button>\n  <button type="button" class="trellis-btn trellis-btn-sm"\n    data-method="DELETE" data-post="/booking/documents/{{id}}"\n    data-confirm="Delete this document?">Delete</button>\n</div>\n{{else}}\n{{#if providers}}<p class="documents-note" style="opacity:0.7;">No documents yet.</p>{{/if}}\n{{/each}}\n','<div data-tab="tracks" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Tracks</div>\n<div data-tab="milestones" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Milestones</div>\n<div data-tab="links" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Song \u2194 Project</div>\n\n<div data-tab-pane="tracks" style="display:none;">\n  <div data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">\n    <input name="song_slug" placeholder="song slug *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="name" placeholder="track name" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="track_type" placeholder="type (master/stem/mixdown/alternate)" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="url" placeholder="file URL / path *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="meta" placeholder="duration,bpm,key (e.g. 3:45,120,Amin)" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/song-tracks">Add track</button>\n  </div>\n  {{#each tracks.data}}\n  <div class="music-manager-row" style="padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n    <div style="font-size:0.85rem;font-weight:600;">{{song_slug}} \u2014 {{#if name}}{{name}}{{else}}{{track_type}}{{/if}}</div>\n    <div style="font-size:0.72rem;opacity:0.65;">\n      {{track_type}}{{#if duration}} \xb7 {{duration}}{{/if}}{{#if bpm}} \xb7 {{bpm}} bpm{{/if}}{{#if key}} \xb7 {{key}}{{/if}}{{#if status}} \xb7 {{status}}{{/if}}\n    </div>\n    <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n      data-method="DELETE" data-post="/admin/song-tracks/{{id}}"\n      data-confirm="Delete this track?">Delete</button>\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No tracks yet.</p>{{/each}}\n</div>\n\n<div data-tab-pane="milestones" style="display:none;">\n  <div data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">\n    <input name="project_slug" placeholder="project slug *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="title" placeholder="title *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="due_date" placeholder="due date (YYYY-MM-DD)" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-body=\'{"status":"pending"}\' data-collect data-post="/admin/milestones">Add milestone</button>\n  </div>\n  {{#each milestones.data}}\n  <div class="music-manager-row" style="padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n    <div style="font-size:0.85rem;font-weight:600;">{{project_slug}} \u2014 {{title}}</div>\n    <div style="font-size:0.72rem;opacity:0.65;">\n      {{#if due_date}}{{due_date}}{{/if}}{{#if status}} \xb7 {{status}}{{/if}}\n    </div>\n    <div style="display:flex;gap:6px;margin-top:4px;">\n      {{#ifeq status pending}}\n      <button type="button" class="trellis-btn trellis-btn-sm"\n        data-method="PUT" data-post="/admin/milestones/{{id}}"\n        data-body=\'{"status":"in_progress"}\'>\u2192 in_progress</button>\n      {{/ifeq}}\n      {{#ifeq status in_progress}}\n      <button type="button" class="trellis-btn trellis-btn-sm"\n        data-method="PUT" data-post="/admin/milestones/{{id}}"\n        data-body=\'{"status":"complete"}\'>\u2192 complete</button>\n      {{/ifeq}}\n      {{#ifeq status complete}}\n      <button type="button" class="trellis-btn trellis-btn-sm"\n        data-method="PUT" data-post="/admin/milestones/{{id}}"\n        data-body=\'{"status":"pending"}\'>\u2192 pending</button>\n      {{/ifeq}}\n      <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n        data-method="DELETE" data-post="/admin/milestones/{{id}}"\n        data-confirm="Delete this milestone?">Delete</button>\n    </div>\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No milestones yet.</p>{{/each}}\n</div>\n\n<div data-tab-pane="links" style="display:none;">\n  <div data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">\n    <input name="song_slug" placeholder="song slug *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="project_slug" placeholder="project slug *" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <input name="role" placeholder="role (single/b-side/demo)" class="trellis-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/song-projects">Link</button>\n  </div>\n  {{#each links.data}}\n  <div class="music-manager-row" style="display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n    <div style="flex:1;min-width:0;">\n      <div style="font-size:0.85rem;font-weight:600;">{{song_slug}} \u2194 {{project_slug}}</div>\n      {{#if role}}<div style="font-size:0.72rem;opacity:0.65;">{{role}}</div>{{/if}}\n    </div>\n    <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n      data-method="DELETE" data-confirm="Unlink this song and project?"\n      data-post="/admin/song-projects?song_slug={{song_slug}}&project_slug={{project_slug}}">Unlink</button>\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No song-project links yet.</p>{{/each}}\n</div>\n','<div data-detail-scope>\n  <div style="display:flex;gap:8px;align-items:center;padding:4px 0 10px;">\n    <input type="search" data-set="q" data-refresh autocomplete="off" placeholder="Search\u2026"\n      style="flex:1;padding:6px 10px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">\n    <select data-set="role" data-refresh\n      style="padding:6px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">\n      <option value="">All roles</option>\n      {{#each users.assignable_roles}}<option value="{{.}}">{{.}}</option>{{/each}}\n    </select>\n  </div>\n\n  <table class="data-table" style="width:100%;border-collapse:collapse;font-size:0.85rem;">\n    <thead>\n      <tr style="text-align:left;opacity:0.7;">\n        <th style="padding:4px 6px;">ID</th><th style="padding:4px 6px;">Name</th>\n        <th style="padding:4px 6px;">Email</th><th style="padding:4px 6px;">Role</th>\n        <th style="padding:4px 6px;">Org tier</th>\n        <th style="padding:4px 6px;">Actions</th>\n      </tr>\n    </thead>\n    <tbody>\n      {{#each users.data}}\n      <tr style="border-top:1px solid rgba(128,128,128,0.12);">\n        <td style="padding:6px;">{{id}}</td>\n        <td style="padding:6px;">{{name}}</td>\n        <td style="padding:6px;">{{email}}</td>\n        <td style="padding:6px;" data-form>\n          <div style="display:flex;gap:4px;align-items:center;">\n            <select name="role" style="padding:3px 6px;font-size:0.8rem;">\n              {{#each role_options}}<option value="{{value}}" {{#if selected}}selected{{/if}}>{{value}}</option>{{/each}}\n            </select>\n            <button type="button" class="trellis-btn trellis-btn-sm"\n              data-method="PUT" data-collect data-post="/users/{{id}}/role">Set</button>\n          </div>\n        </td>\n        <td style="padding:6px;" data-form>\n          <div style="display:flex;gap:4px;align-items:center;">\n            <select name="org_tier" style="padding:3px 6px;font-size:0.8rem;">\n              {{#each tier_options}}<option value="{{value}}" {{#if selected}}selected{{/if}}>{{label}}</option>{{/each}}\n            </select>\n            <button type="button" class="trellis-btn trellis-btn-sm"\n              data-method="PUT" data-collect data-post="/users/{{id}}/tier">Set</button>\n          </div>\n        </td>\n        <td style="padding:6px;">\n          <button type="button" class="trellis-btn trellis-btn-sm" title="View permissions"\n            data-detail="/users/{{id}}/permissions">\ud83d\udd11</button>\n          <button type="button" class="trellis-btn trellis-btn-sm"\n            data-method="PUT" data-prompt="Permissions for {{email}} (comma-separated):"\n            data-prompt-field="permissions" data-post="/users/{{id}}/permissions">Perms</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" title="Grant badge"\n            data-method="PUT" data-prompt="Badge to grant {{email}}:"\n            data-prompt-field="badge" data-post="/users/{{id}}/badges">Badge</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" title="Revoke badge"\n            data-method="DELETE" data-prompt="Badge to revoke from {{email}}:"\n            data-prompt-field="badge" data-post="/users/{{id}}/badges">Revoke</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n            data-method="DELETE" data-post="/users/{{id}}"\n            data-confirm="Delete user {{email}}?">Delete</button>\n        </td>\n      </tr>\n      {{else}}<tr><td colspan="6" style="padding:12px;opacity:0.7;">No users match the current filters.</td></tr>{{/each}}\n    </tbody>\n  </table>\n\n  <div data-detail-out style="margin-top:10px;display:none;"></div>\n\n  <details style="margin-top:14px;">\n    <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ Add User</summary>\n    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;display:flex;gap:6px;flex-wrap:wrap;">\n      <input name="name" placeholder="Name *" required style="padding:5px 8px;font-size:0.8rem;min-width:140px;">\n      <input name="email" type="email" autocomplete="off" placeholder="Email *" required style="padding:5px 8px;font-size:0.8rem;min-width:180px;">\n      <input name="password" type="password" autocomplete="new-password" placeholder="Password *" required style="padding:5px 8px;font-size:0.8rem;min-width:140px;">\n      <input name="password_confirmation" type="password" autocomplete="new-password" placeholder="Confirm password *" required style="padding:5px 8px;font-size:0.8rem;min-width:140px;">\n      <select name="role" style="padding:5px 8px;font-size:0.8rem;">\n        {{#each users.assignable_roles}}<option value="{{.}}">{{.}}</option>{{/each}}\n      </select>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/users">Create</button>\n    </div>\n  </details>\n</div>\n','<div>\n  <div style="display:flex;gap:8px;align-items:center;padding:4px 0 10px;flex-wrap:wrap;">\n    <input type="search" data-set="q" data-refresh autocomplete="off" placeholder="Search\u2026"\n      style="flex:1;min-width:160px;padding:6px 10px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">\n    <select data-set="node_id" data-refresh\n      style="padding:6px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">\n      <option value="">All nodes</option>\n      {{#each nodes.nodes}}<option value="{{id}}">{{display_name}}</option>{{/each}}\n    </select>\n    <select data-set="developer" data-refresh\n      style="padding:6px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">\n      <option value="">All users</option>\n      <option value="1">Developers</option>\n      <option value="0">Non-developers</option>\n    </select>\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-method="POST" data-post="/admin/network/users/sync"\n      data-confirm="Sync the user directory from all reachable nodes?">\u27f3 Sync now</button>\n  </div>\n\n  <table class="data-table" style="width:100%;border-collapse:collapse;font-size:0.85rem;">\n    <thead>\n      <tr style="text-align:left;opacity:0.7;">\n        <th style="padding:4px 6px;">Node</th><th style="padding:4px 6px;">Name</th>\n        <th style="padding:4px 6px;">Email</th><th style="padding:4px 6px;">Role</th>\n        <th style="padding:4px 6px;">Developer</th><th style="padding:4px 6px;">Last active</th>\n        <th style="padding:4px 6px;">Actions</th>\n      </tr>\n    </thead>\n    <tbody>\n      {{#each users.data}}\n      <tr style="border-top:1px solid rgba(128,128,128,0.12);">\n        <td style="padding:6px;">{{node.display_name}}</td>\n        <td style="padding:6px;">{{name}}</td>\n        <td style="padding:6px;">{{email}}</td>\n        <td style="padding:6px;">\n          <select data-change-post="/admin/network/users/{{id}}/role" data-change-field="role"\n            style="padding:3px 6px;font-size:0.8rem;">\n            <option value="user" {{#ifeq role user}}selected{{/ifeq}}>user</option>\n            <option value="admin" {{#ifeq role admin}}selected{{/ifeq}}>admin</option>\n          </select>\n        </td>\n        <td style="padding:6px;">\n          <select data-change-post="/admin/network/users/{{id}}/developer" data-change-field="is_developer"\n            style="padding:3px 6px;font-size:0.8rem;">\n            {{#if is_developer}}\n            <option value="1" selected>Developer</option><option value="0">User</option>\n            {{else}}\n            <option value="0" selected>User</option><option value="1">Developer</option>\n            {{/if}}\n          </select>\n        </td>\n        <td style="padding:6px;font-size:0.8rem;opacity:0.8;">{{last_activity}}</td>\n        <td style="padding:6px;">\n          <button type="button" class="trellis-btn trellis-btn-sm"\n            data-method="POST"\n            data-prompt="New password for {{email}} on {{node.display_name}} (min 8 chars):"\n            data-prompt-field="password"\n            data-post="/admin/network/users/{{id}}/reset-password"\n            data-confirm="Reset {{email}}\'s password? They will be signed out everywhere.">Reset</button>\n        </td>\n      </tr>\n      {{else}}<tr><td colspan="7" style="padding:12px;opacity:0.7;">No network users yet \u2014 run \u201cSync now\u201d or wait for the hourly sync.</td></tr>{{/each}}\n    </tbody>\n  </table>\n  <div style="margin-top:8px;font-size:0.75rem;opacity:0.6;">\n    Directory mirrors remote_admin nodes \u2014 credentials stay on each node; role and password actions are proxied to the user\'s home node.\n  </div>\n</div>\n','<div data-form>\n  {{#each schema.profile_fields}}\n    {{#ifeq type image}}\n    <div style="margin-bottom:14px;text-align:center;">\n      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>\n      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:6px;">{{description}}</div>{{/if}}\n      <img src="{{#if user.avatar_url}}{{user.avatar_url}}{{else}}/assets/user/blank_avatar.jpg{{/if}}"\n        style="width:100px;height:100px;object-fit:cover;border-radius:4px;margin-bottom:8px;">\n      <div style="display:flex;gap:6px;justify-content:center;flex-wrap:wrap;">\n        {{#if user.avatar_url}}\n        <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n          data-method="DELETE" data-post="/profile/avatar">Remove Avatar</button>\n        {{/if}}\n        <details style="display:inline-block;">\n          <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">Upload New Avatar</summary>\n          <div style="margin-top:6px;">\n            <input type="file" name="avatar" data-file="avatar" accept="image/*" style="font-size:0.8rem;">\n            <button type="button" class="trellis-btn trellis-btn-sm" data-upload="/profile/avatar">Upload</button>\n          </div>\n        </details>\n        <details style="display:inline-block;">\n          <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">Choose from Existing</summary>\n          <div style="margin-top:6px;display:flex;gap:6px;flex-wrap:wrap;">\n            {{#each assets}}\n            <div style="text-align:center;">\n              <img src="{{url}}" style="width:48px;height:48px;object-fit:cover;border-radius:4px;display:block;">\n              <button type="button" class="trellis-btn trellis-btn-sm"\n                data-method="POST" data-post="/profile/avatar/set"\n                data-body=\'{"asset_id":{{id}}}\'>Use</button>\n            </div>\n            {{else}}<span style="font-size:0.8rem;opacity:0.6;">No image assets found.</span>{{/each}}\n          </div>\n        </details>\n      </div>\n    </div>\n    {{else}}\n    {{#ifeq type textarea}}\n    <div style="margin-bottom:12px;">\n      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>\n      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}\n      <textarea name="{{name}}" class="trellis-input"\n        style="width:100%;min-height:80px;box-sizing:border-box;"{{#if maxLength}} maxlength="{{maxLength}}"{{/if}}>{{value}}</textarea>\n    </div>\n    {{else}}\n    {{#ifeq type url}}\n    <div style="margin-bottom:12px;">\n      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>\n      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}\n      <input type="url" name="{{name}}" value="{{value}}" class="trellis-input" style="width:100%;box-sizing:border-box;">\n    </div>\n    {{else}}\n    {{#ifeq type email}}\n    <div style="margin-bottom:12px;">\n      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>\n      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}\n      <input type="email" name="{{name}}" value="{{value}}" class="trellis-input" style="width:100%;box-sizing:border-box;">\n    </div>\n    {{else}}\n    <div style="margin-bottom:12px;">\n      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>\n      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}\n      <input type="text" name="{{name}}" value="{{value}}" class="trellis-input" style="width:100%;box-sizing:border-box;">\n    </div>\n    {{/ifeq}}\n    {{/ifeq}}\n    {{/ifeq}}\n    {{/ifeq}}\n  {{/each}}\n\n  <div style="margin-bottom:12px;">\n    <label style="display:block;margin-bottom:4px;">Name *</label>\n    <input type="text" name="name" value="{{user.name}}" required class="trellis-input" style="width:100%;box-sizing:border-box;">\n  </div>\n  <div style="margin-bottom:12px;">\n    <label style="display:block;margin-bottom:4px;">Email *</label>\n    <input type="email" name="email" value="{{user.email}}" required class="trellis-input" style="width:100%;box-sizing:border-box;">\n  </div>\n  <div style="margin-bottom:12px;">\n    <label style="display:block;margin-bottom:4px;">New password (leave blank to keep)</label>\n    <input type="password" name="password" autocomplete="new-password" class="trellis-input" style="width:100%;box-sizing:border-box;">\n  </div>\n  <div style="margin-bottom:12px;">\n    <label style="display:block;margin-bottom:4px;">Confirm new password</label>\n    <input type="password" name="password_confirmation" autocomplete="new-password" class="trellis-input" style="width:100%;box-sizing:border-box;">\n  </div>\n\n  <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n    data-method="PUT" data-post="/auth/profile">Save Profile</button>\n</div>\n','<div data-tab="orders" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Orders</div>\n<div data-tab="donations" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Donations</div>\n<div data-tab="settings" class="trellis-btn trellis-btn-sm" style="cursor:pointer;">Payment links</div>\n\n<div data-tab-pane="orders" style="display:none;">\n  <select data-set="sale_status" data-refresh\n    style="margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    <option value="">All statuses</option>\n    <option value="pending">pending</option>\n    <option value="paid">paid</option>\n    <option value="fulfilled">fulfilled</option>\n    <option value="refunded">refunded</option>\n  </select>\n  {{#each sales.data}}\n  <div class="commerce-admin-row" data-form style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <div style="display:flex;justify-content:space-between;">\n      <strong style="font-size:0.85rem;">{{merch_slug}} \xd7{{quantity}}</strong>\n      <span style="font-size:0.85rem;">{{total_label}}</span>\n    </div>\n    <div style="font-size:0.72rem;opacity:0.65;">\n      {{#if customer_info.name}}{{customer_info.name}}{{else}}Customer{{/if}}{{#if customer_info.email}} &lt;{{customer_info.email}}&gt;{{/if}}\n      \xb7 {{status}} \xb7 {{fulfillment_status}}{{#if sale_date}} \xb7 {{sale_date}}{{/if}}\n    </div>\n    <div style="display:flex;gap:6px;margin-top:4px;align-items:center;">\n      <select name="status" style="padding:3px 6px;font-size:0.8rem;">\n        <option value="pending"{{#ifeq status pending}} selected{{/ifeq}}>pending</option>\n        <option value="paid"{{#ifeq status paid}} selected{{/ifeq}}>paid</option>\n        <option value="refunded"{{#ifeq status refunded}} selected{{/ifeq}}>refunded</option>\n        <option value="cancelled"{{#ifeq status cancelled}} selected{{/ifeq}}>cancelled</option>\n      </select>\n      <select name="fulfillment_status" style="padding:3px 6px;font-size:0.8rem;">\n        <option value="unfulfilled"{{#ifeq fulfillment_status unfulfilled}} selected{{/ifeq}}>unfulfilled</option>\n        <option value="fulfilled"{{#ifeq fulfillment_status fulfilled}} selected{{/ifeq}}>fulfilled</option>\n        <option value="shipped"{{#ifeq fulfillment_status shipped}} selected{{/ifeq}}>shipped</option>\n      </select>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n        data-method="PUT" data-post="/admin/merch-sales/{{id}}">Save</button>\n    </div>\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No merch orders yet.</p>{{/each}}\n</div>\n\n<div data-tab-pane="donations" style="display:none;">\n  {{#each donations.data}}\n  <div class="commerce-admin-row" style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <div style="display:flex;justify-content:space-between;">\n      <strong style="font-size:0.85rem;">{{amount_label}}</strong>\n      <span style="font-size:0.8rem;opacity:0.8;">{{#if acknowledged}}acknowledged{{else}}new{{/if}}</span>\n    </div>\n    <div style="font-size:0.72rem;opacity:0.65;">\n      {{#if donor_info.name}}{{donor_info.name}}{{else}}Anonymous{{/if}}\n      \xb7 {{payment_method}} \xb7 {{status}}{{#if message}} \u2014 {{message}}{{/if}}\n    </div>\n    {{#if acknowledged}}{{else}}\n    <button type="button" class="trellis-btn trellis-btn-sm" style="margin-top:4px;"\n      data-method="PUT" data-post="/admin/donations/{{id}}"\n      data-body=\'{"acknowledge":true}\'>Acknowledge</button>\n    {{/if}}\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No donations yet.</p>{{/each}}\n</div>\n\n<div data-tab-pane="settings" style="display:none;">\n  <p style="font-size:0.78rem;opacity:0.65;margin:0 0 10px;">\n    Checkout links used for donations and products without their own URL.\n  </p>\n  {{#each settings.data}}\n  <div class="commerce-admin-row" data-form style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <input type="hidden" name="platform" value="{{platform}}">\n    <strong style="font-size:0.85rem;">{{platform}}</strong>\n    <div style="display:flex;gap:6px;margin-top:4px;align-items:center;">\n      <input type="text" name="checkout_url" placeholder="https://\u2026 checkout URL"\n        value="{{config.checkout_url}}"\n        style="flex:1;padding:5px 8px;font-size:0.8rem;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;">\n      <label style="font-size:0.78rem;display:flex;gap:4px;align-items:center;white-space:nowrap;">\n        <input type="checkbox" name="is_active"{{#if is_active}} checked{{/if}}> active\n      </label>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n        data-method="PUT" data-post="/admin/payment-settings">Save</button>\n    </div>\n  </div>\n  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No payment settings configured.</p>{{/each}}\n</div>\n','{{#if providers}}\n<div style="display:flex;gap:6px;margin-bottom:8px;">\n  <select data-set="cf" data-refresh\n    style="flex:1;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    <option value="">All clients</option>\n    {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}\n  </select>\n</div>\n\n<details style="margin-bottom:10px;">\n  <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ Note</summary>\n  <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n    <select name="client_user_id" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;">\n      <option value="">Select client\u2026</option>\n      {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}\n    </select>\n    <select name="appointment_id" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;">\n      <option value="">No linked appointment</option>\n      {{#each appointments.appointments}}<option value="{{id}}">{{when_label}} \xb7 {{client_name}}</option>{{/each}}\n    </select>\n    <textarea name="body" rows="4" placeholder="Session notes\u2026"\n      style="width:100%;box-sizing:border-box;margin-bottom:6px;padding:6px 8px;font-size:0.85rem;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;"></textarea>\n    <select name="visibility" style="width:100%;margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">\n      <option value="practitioner">Practitioner only</option>\n      <option value="client_summary">Share summary with client</option>\n    </select>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n      data-post="/booking/admin/notes">Save note</button>\n  </div>\n</details>\n{{else}}\n<p style="opacity:0.7;font-size:0.85rem;">No booking provider yet \u2014 finish setup to start taking notes.</p>\n{{/if}}\n\n{{#each notes.notes}}\n<div class="treatment-notes-row" style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n  <div style="display:flex;align-items:center;gap:8px;margin-bottom:4px;">\n    <span style="font-weight:600;font-size:0.85rem;">{{client_name}}</span>\n    <span style="font-size:0.75rem;opacity:0.6;">{{created_label}}</span>\n    <span style="font-size:0.7rem;padding:1px 6px;border-radius:8px;border:1px solid rgba(128,128,128,0.4);opacity:0.8;">\n      {{#ifeq visibility client_summary}}shared{{else}}private{{/ifeq}}\n    </span>\n    <span style="flex:1;"></span>\n    <details style="display:inline-block;">\n      <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">Edit</summary>\n      <div data-form style="margin-top:6px;padding:8px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n        <textarea name="body" rows="4"\n          style="width:100%;box-sizing:border-box;margin-bottom:6px;padding:6px 8px;font-size:0.85rem;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;">{{body}}</textarea>\n        <select name="visibility" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;">\n          <option value="practitioner"{{#ifeq visibility practitioner}} selected{{/ifeq}}>Practitioner only</option>\n          <option value="client_summary"{{#ifeq visibility client_summary}} selected{{/ifeq}}>Share summary with client</option>\n        </select>\n        <select name="appointment_id" style="width:100%;margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">\n          {{#each appointment_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{label}}</option>{{/each}}\n        </select>\n        <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n          data-method="PUT" data-post="/booking/admin/notes/{{id}}">Update note</button>\n      </div>\n    </details>\n    <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;"\n      data-method="DELETE" data-post="/booking/admin/notes/{{id}}"\n      data-confirm="Delete this note?">Delete</button>\n  </div>\n  <div style="font-size:0.85rem;white-space:pre-wrap;">{{body}}</div>\n</div>\n{{else}}\n{{#if providers}}<p style="opacity:0.7;font-size:0.85rem;">No treatment notes yet.</p>{{/if}}\n{{/each}}\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div data-tab-bar style="display:flex;gap:12px;padding:10px 16px;border-bottom:1px solid var(--border,#e9ecef);">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-tab="pages">Pages and Routes</button>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-tab="users">User configuration</button>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-tab="website">Website configuration</button>\n    <span style="flex:1"></span>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-refresh>\u21bb Refresh</button>\n  </div>\n\n  <div data-tab-pane="pages" style="flex:1;overflow:hidden;">\n   <div style="display:flex;height:100%;">\n    {{#if ws.page}}\n    <div style="width:220px;border-right:1px solid var(--border,#e9ecef);overflow-y:auto;padding:12px;">\n      <div style="font-weight:600;margin-bottom:8px;">Pages</div>\n      {{#each ws.pages}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="page={{slug}}" style="display:block;width:100%;text-align:left;margin-bottom:4px;{{#ifeq selected true}}font-weight:700;{{/ifeq}}">{{title}}</button>\n      {{/each}}\n    </div>\n    <div style="flex:1;overflow-y:auto;padding:16px;">\n      <h3 style="margin:0 0 12px 0;">Active Layout: {{ws.route}}</h3>\n      <div style="display:flex;flex-direction:column;gap:8px;margin-bottom:16px;">\n        {{#each ws.sections}}\n        <div style="display:flex;justify-content:space-between;align-items:center;border:1px solid rgba(128,128,128,0.2);border-radius:6px;padding:10px 12px;">\n          <div>\n            <strong>\ud83e\udde9 {{type}}</strong>\n            <small style="color:#64748b;display:block;">ID: {{id}}{{#if preview}} \u2014 {{preview}}{{/if}}</small>\n          </div>\n          <div style="display:flex;gap:6px;align-items:center;">\n            {{#if editor}}\n            <details style="position:relative;">\n              <summary style="cursor:pointer;font-size:0.75rem;opacity:0.8;list-style:none;">\u270f\ufe0f Edit content</summary>\n              <div style="position:absolute;right:0;top:100%;z-index:6;background:var(--trellis-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:12px;width:340px;max-height:60vh;overflow-y:auto;">\n                <div style="font-size:0.78rem;font-weight:600;margin-bottom:8px;">Edit content \u2014 {{editor.type}}</div>\n                <form data-form style="display:flex;flex-direction:column;gap:8px;">\n                  {{#ifeq editor.method POST}}\n                  <input type="hidden" name="page_slug" value="{{ws.page}}">\n                  <input type="hidden" name="section_id" value="{{id}}">\n                  <input type="hidden" name="type" value="{{type}}">\n                  <input type="hidden" name="status" value="published">\n                  <input type="hidden" name="share_scope" value="public">\n                  {{/ifeq}}\n                  {{#each editor.fields}}\n                  {{#ifeq input textarea}}\n                  <label style="font-size:0.72rem;">{{label}}<textarea name="{{key}}" rows="3" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.78rem;">{{value}}</textarea></label>\n                  {{else}}\n                  {{#ifeq input checkbox}}\n                  <label style="font-size:0.72rem;display:flex;gap:6px;align-items:center;"><input type="checkbox" name="{{key}}" {{#ifeq value 1}}checked{{/ifeq}}> {{label}}</label>\n                  {{else}}\n                  <label style="font-size:0.72rem;">{{label}}<input type="{{input}}" name="{{key}}" value="{{value}}" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.78rem;"></label>\n                  {{/ifeq}}\n                  {{/ifeq}}\n                  {{/each}}\n                  <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="{{editor.save_url}}" data-method="{{editor.method}}">Save content</button>\n                </form>\n              </div>\n            </details>\n            {{/if}}\n            <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/pages/{{ws.page}}/sections/{{id}}" data-confirm="Delete this section?">\u274c</button>\n          </div>\n        </div>\n        {{/each}}\n      </div>\n      <div data-drop-post="/admin/page-workspace/sections" data-drop-body=\'{"page":"{{page}}"}\' style="border:2px dashed var(--accent,#2b9348);border-radius:6px;padding:24px;text-align:center;">\n        <strong>(+) Drag element from palette here</strong> to append to page mapping.\n      </div>\n    </div>\n    <div style="width:260px;border-left:1px solid var(--border,#e9ecef);overflow-y:auto;padding:12px;">\n      <div style="font-weight:600;margin-bottom:8px;">Component Palette</div>\n      {{#each palette.components}}\n      <div draggable="true" data-drag-type="{{type}}" style="padding:10px;margin-bottom:8px;border:1px solid rgba(128,128,128,0.2);border-radius:6px;cursor:grab;">\n        <strong style="display:block;font-size:0.8rem;">{{label}}</strong>\n        <small style="color:#64748b;">{{desc}}</small>\n      </div>\n      {{/each}}\n    </div>\n    {{else}}\n    <div style="padding:24px;opacity:0.6;">Loading workspace\u2026</div>\n    {{/if}}\n   </div>\n  </div>\n\n  <div data-tab-pane="users" style="flex:1;overflow-y:auto;padding:16px;display:none;">\n    <h3 style="margin:0 0 12px 0;">\ud83d\udc65 User organization</h3>\n    <div style="font-size:0.8rem;opacity:0.7;margin-bottom:12px;">Organize users into departments, teams, and design groups.</div>\n\n    <details style="margin-bottom:14px;">\n      <summary style="cursor:pointer;font-size:0.82rem;opacity:0.85;">+ New organization unit</summary>\n      <form data-form style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-top:8px;">\n        <input name="name" type="text" placeholder="Name" style="padding:5px 8px;font-size:0.8rem;">\n        <select name="type" style="padding:5px 8px;font-size:0.8rem;">\n          <option value="department">department</option>\n          <option value="team">team</option>\n          <option value="group">group</option>\n        </select>\n        <input name="description" type="text" placeholder="Description (optional)" style="padding:5px 8px;font-size:0.8rem;">\n        <select name="parent_id" style="padding:5px 8px;font-size:0.8rem;">\n          <option value="">No parent</option>\n          {{#each orgs.organization_units}}<option value="{{id}}">{{name}}</option>{{/each}}\n        </select>\n        <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/organization-units">Create</button>\n      </form>\n    </details>\n\n    {{#each orgs.organization_units}}\n    <div style="border:1px solid rgba(128,128,128,0.2);border-radius:6px;padding:12px;margin-bottom:10px;">\n      <div style="display:flex;justify-content:space-between;align-items:center;">\n        <div>\n          <strong>{{name}}</strong>\n          <small style="color:#64748b;display:block;">{{type}} \xb7 {{members_count}} member(s){{#if parent_name}} \xb7 under {{parent_name}}{{/if}}</small>\n        </div>\n        <div style="display:flex;gap:6px;">\n          <details style="position:relative;">\n            <summary style="cursor:pointer;font-size:0.75rem;opacity:0.8;list-style:none;">Members</summary>\n            <div style="position:absolute;right:0;top:100%;z-index:6;background:var(--trellis-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:12px;width:360px;">\n              <div style="font-size:0.78rem;font-weight:600;margin-bottom:8px;">Members</div>\n              {{#each member_rows}}\n              <div style="display:flex;justify-content:space-between;align-items:center;padding:4px 0;font-size:0.78rem;">\n                <span>{{name}} <small style="opacity:0.6;">{{email}}{{#if title}} \xb7 {{title}}{{/if}}</small></span>\n                <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="{{remove_url}}" data-confirm="Remove this member?">\u2715</button>\n              </div>\n              {{else}}\n              <div style="font-size:0.75rem;opacity:0.6;">No members yet.</div>\n              {{/each}}\n              <form data-form style="display:flex;gap:6px;align-items:center;margin-top:8px;">\n                <select name="user_id" style="flex:1;font-size:0.75rem;padding:4px 6px;">\n                  {{#each member_options}}<option value="{{value}}">{{label}}</option>{{/each}}\n                </select>\n                <input name="title" type="text" placeholder="Title" style="width:90px;font-size:0.75rem;padding:4px 6px;">\n                <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/organization-units/{{id}}/members">Add</button>\n              </form>\n            </div>\n          </details>\n          <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/organization-units/{{id}}" data-confirm="Delete this organization unit?">\ud83d\uddd1</button>\n        </div>\n      </div>\n    </div>\n    {{else}}\n    <div style="font-size:0.8rem;opacity:0.6;">No organization units yet.</div>\n    {{/each}}\n  </div>\n\n  <div data-tab-pane="website" style="flex:1;overflow-y:auto;padding:16px;display:none;">\n    <h3 style="margin:0 0 16px 0;">\u2699\ufe0f General settings</h3>\n    <form data-form style="display:flex;flex-direction:column;gap:10px;max-width:560px;margin-bottom:24px;">\n      <label style="font-size:0.78rem;font-weight:600;">Site title<input name="site_title" type="text" value="{{site.site.title}}" style="width:100%;margin-top:3px;padding:6px 8px;font-size:0.82rem;"></label>\n      <label style="font-size:0.78rem;font-weight:600;">Site description<textarea name="site_description" rows="3" style="width:100%;margin-top:3px;padding:6px 8px;font-size:0.82rem;">{{site.site.description}}</textarea></label>\n      <label style="font-size:0.78rem;font-weight:600;">Theme<input name="site_theme" type="text" value="{{site.site.theme}}" style="width:100%;margin-top:3px;padding:6px 8px;font-size:0.82rem;"></label>\n      <div><button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/site-config" data-method="PUT">\ud83d\udcbe Save general settings</button></div>\n    </form>\n\n    <h3 style="margin:0 0 8px 0;padding-top:16px;border-top:1px solid var(--border,#e9ecef);">\ud83c\udfa8 Theme &amp; design tokens</h3>\n    <div style="font-size:0.75rem;opacity:0.6;margin-bottom:8px;">category.key inputs \u2014 saved together.</div>\n    <form data-form style="display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:8px;margin-bottom:12px;">\n      {{#each tokens.token_rows}}\n      <label style="font-size:0.72rem;">{{category}}.{{key}}<input type="text" name="{{dot_key}}" value="{{value}}" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.78rem;"></label>\n      {{/each}}\n      <div style="grid-column:1/-1;"><button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/design-tokens" data-method="PUT">\ud83d\udcbe Save design tokens</button></div>\n    </form>\n  </div>\n</div>\n\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;overflow-y:auto;">\n  {{#if grid.week_label}}\n  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:6px;">\n    <span class="trellis-widget-title">Availability</span>\n    <div style="display:flex;align-items:center;gap:6px;">\n      <select name="provider_id" data-set="pid" data-refresh style="font-size:0.8rem;padding:2px 4px;">\n        {{#each providers}}\n        <option value="{{id}}">{{name}}</option>\n        {{/each}}\n      </select>\n      <span style="font-size:0.8rem;font-weight:600;">{{grid.week_label}}</span>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-refresh>\u21bb</button>\n    </div>\n  </div>\n\n  <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-bottom:6px;">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-var="tool=open">+ Hours</button>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-var="tool=off">Block</button>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-var="tool=vacation">Vacation</button>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-var="tool=">Clear</button>\n    <span style="font-size:0.72rem;opacity:0.6;">pick a tool, then drag across a day (vacation: click a day)</span>\n  </div>\n\n  <div data-paint-post="/booking/admin/blocks" style="display:flex;gap:4px;margin-bottom:10px;">\n    {{#each grid.days}}\n    <div style="flex:1;min-width:0;">\n      <div style="text-align:center;font-size:0.7rem;font-weight:600;padding:2px 0;{{#ifeq is_today true}}background:rgba(90,140,90,0.25);border-radius:4px;{{/ifeq}}">{{dow_label}}</div>\n      <div style="position:relative;height:704px;border:1px solid rgba(128,128,128,0.15);border-radius:4px;overflow:hidden;">\n        {{#each cells}}\n        <div data-paint data-day="{{day}}" data-min="{{min}}" data-date="{{date}}" style="height:22px;border-bottom:1px solid rgba(128,128,128,0.07);"></div>\n        {{/each}}\n        {{#each bars}}\n        <div class="{{bar_class}}" style="position:absolute;left:2px;right:2px;{{style}}{{#ifeq bar_class avail-off}}background:rgba(200,80,80,0.35);{{else}}background:rgba(90,160,90,0.3);{{/ifeq}}border-radius:3px;font-size:0.62rem;padding:1px 3px;overflow:hidden;white-space:nowrap;{{#ifeq inactive true}}opacity:0.45;{{/ifeq}}">{{text}}</div>\n        {{/each}}\n      </div>\n    </div>\n    {{/each}}\n  </div>\n\n  <div class="trellis-widget-title" style="margin-bottom:4px;">Weekly hours</div>\n  {{#if grid.weekly_blocks}}\n  <div style="display:flex;flex-direction:column;gap:4px;margin-bottom:8px;">\n    {{#each grid.weekly_blocks}}\n    <div style="display:flex;align-items:center;gap:8px;padding:4px 6px;border:1px solid rgba(128,128,128,0.15);border-radius:4px;font-size:0.78rem;">\n      <span style="font-weight:600;min-width:56px;">{{when_label}}</span>\n      <span style="opacity:0.75;">{{time_label}}</span>\n      <span style="{{#ifeq kind_label Blocked}}color:#c87878;{{else}}color:#5aa05a;{{/ifeq}}font-weight:600;">{{kind_label}}</span>\n      <span style="opacity:0.6;flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{skills_label}}</span>\n      <span style="opacity:{{#ifeq active true}}1{{else}}0.4{{/ifeq}};">{{#ifeq active true}}active{{else}}inactive{{/ifeq}}</span>\n      {{#ifeq active true}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body=\'{"active":0}\'>Deactivate</button>\n      {{else}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body=\'{"active":1}\'>Activate</button>\n      {{/ifeq}}\n      <details style="position:relative;">\n        <summary style="cursor:pointer;font-size:0.72rem;opacity:0.7;list-style:none;">edit</summary>\n        <form data-form style="position:absolute;right:0;top:100%;z-index:5;background:var(--trellis-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:8px;display:flex;gap:6px;align-items:center;width:280px;">\n          <input name="service_ids" type="text" value="{{service_ids_csv}}" placeholder="service ids, comma-separated (empty = all)" style="flex:1;font-size:0.72rem;padding:4px 6px;">\n          <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="{{edit_url}}" data-method="PUT">Save</button>\n        </form>\n      </details>\n      <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="{{delete_url}}" data-confirm="Delete this availability block?">\u2715</button>\n    </div>\n    {{/each}}\n  </div>\n  {{else}}\n  <div style="font-size:0.75rem;opacity:0.6;margin-bottom:8px;">No recurring hours set \u2014 clients see no open slots.</div>\n  {{/if}}\n\n  <details style="margin-bottom:10px;">\n    <summary style="cursor:pointer;font-size:0.78rem;opacity:0.8;">+ Add weekly hours</summary>\n    <form data-form style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-top:6px;">\n      <input type="hidden" name="provider_id" value="{{grid.provider_id}}">\n      <input type="hidden" name="schedule_type" value="weekly">\n      <select name="kind" style="font-size:0.78rem;padding:3px 6px;">\n        {{#each grid.kinds}}<option value="{{value}}">{{label}}</option>{{/each}}\n      </select>\n      <select name="weekday" style="font-size:0.78rem;padding:3px 6px;">\n        {{#each grid.weekdays}}<option value="{{value}}"{{#ifeq selected true}} selected{{/ifeq}}>{{label}}</option>{{/each}}\n      </select>\n      <input name="start" type="time" value="09:00" style="font-size:0.78rem;padding:3px 6px;">\n      <input name="end" type="time" value="17:00" style="font-size:0.78rem;padding:3px 6px;">\n      <select name="service_id" style="font-size:0.78rem;padding:3px 6px;">\n        <option value="">All services</option>\n        {{#each grid.services}}<option value="{{id}}">{{label}}</option>{{/each}}\n      </select>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/booking/admin/blocks">Add</button>\n    </form>\n  </details>\n\n  <div class="trellis-widget-title" style="margin-bottom:4px;">Date overrides</div>\n  {{#if grid.date_blocks}}\n  <div style="display:flex;flex-direction:column;gap:4px;">\n    {{#each grid.date_blocks}}\n    <div style="display:flex;align-items:center;gap:8px;padding:4px 6px;border:1px solid rgba(128,128,128,0.15);border-radius:4px;font-size:0.78rem;">\n      <span style="font-weight:600;min-width:86px;">{{when_label}}</span>\n      <span style="opacity:0.75;">{{time_label}}</span>\n      <span style="{{#ifeq kind_label Blocked}}color:#c87878;{{else}}color:#5aa05a;{{/ifeq}}font-weight:600;">{{kind_label}}</span>\n      <span style="opacity:0.6;flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{skills_label}}</span>\n      <span style="opacity:{{#ifeq active true}}1{{else}}0.4{{/ifeq}};">{{#ifeq active true}}active{{else}}inactive{{/ifeq}}</span>\n      {{#ifeq active true}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body=\'{"active":0}\'>Deactivate</button>\n      {{else}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body=\'{"active":1}\'>Activate</button>\n      {{/ifeq}}\n      <details style="position:relative;">\n        <summary style="cursor:pointer;font-size:0.72rem;opacity:0.7;list-style:none;">edit</summary>\n        <form data-form style="position:absolute;right:0;top:100%;z-index:5;background:var(--trellis-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:8px;display:flex;gap:6px;align-items:center;width:280px;">\n          <input name="service_ids" type="text" value="{{service_ids_csv}}" placeholder="service ids, comma-separated (empty = all)" style="flex:1;font-size:0.72rem;padding:4px 6px;">\n          <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="{{edit_url}}" data-method="PUT">Save</button>\n        </form>\n      </details>\n      <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="{{delete_url}}" data-confirm="Delete this availability block?">\u2715</button>\n    </div>\n    {{/each}}\n  </div>\n  {{else}}\n  <div style="font-size:0.75rem;opacity:0.6;">No date overrides yet \u2014 drag on the grid above to create them.</div>\n  {{/if}}\n  {{/if}}\n</div>\n\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  {{#if schedule.schedule.view}}\n  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">\n    <div style="display:flex;gap:4px;">\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="view=month" style="opacity:{{#ifeq schedule.schedule.view month}}1{{else}}0.55{{/ifeq}};font-weight:{{#ifeq schedule.schedule.view month}}700{{else}}400{{/ifeq}};">Month</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="view=week" style="opacity:{{#ifeq schedule.schedule.view week}}1{{else}}0.55{{/ifeq}};font-weight:{{#ifeq schedule.schedule.view week}}700{{else}}400{{/ifeq}};">Week</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="view=day" style="opacity:{{#ifeq schedule.schedule.view day}}1{{else}}0.55{{/ifeq}};font-weight:{{#ifeq schedule.schedule.view day}}700{{else}}400{{/ifeq}};">Day</button>\n    </div>\n    <div style="display:flex;align-items:center;gap:6px;">\n      <select name="provider_id" data-set="pid" data-refresh style="font-size:0.8rem;padding:2px 4px;">\n        {{#each providers}}\n        <option value="{{id}}">{{name}}</option>\n        {{/each}}\n      </select>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="cursor={{schedule.schedule.prev_cursor}}">\u2039</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="cursor={{schedule.schedule.today_cursor}};day={{schedule.schedule.today_day}}">Today</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="cursor={{schedule.schedule.next_cursor}}">\u203a</button>\n      <span class="trellis-widget-title" style="margin-left:8px;">{{schedule.schedule.period_label}}</span>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-refresh>\u21bb</button>\n    </div>\n  </div>\n\n  {{#ifeq schedule.schedule.view month}}\n  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;margin-bottom:4px;">\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Su</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Mo</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Tu</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">We</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Th</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Fr</div>\n    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Sa</div>\n  </div>\n  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;">\n    {{#each schedule.schedule.cells}}\n    {{#if blank}}<div></div>{{else}}\n    <button type="button" data-var="{{#ifeq is_selected true}}day={{else}}day={{date}}{{/ifeq}}" style="{{cell_style}}">\n      <span style="{{num_style}}">{{day_num}}</span>\n      {{#if count}}<span style="font-size:0.62rem;background:rgba(90,140,90,0.7);color:#fff;border-radius:8px;padding:0 5px;margin-top:2px;">{{count}}</span>{{/if}}\n    </button>\n    {{/if}}\n    {{/each}}\n  </div>\n  {{/ifeq}}\n\n  {{#ifeq schedule.schedule.view week}}\n  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;">\n    {{#each schedule.schedule.days}}\n    <button type="button" data-var="{{#ifeq is_selected true}}day={{else}}day={{date}}{{/ifeq}}" style="{{header_style}}">\n      <span style="font-size:0.62rem;opacity:0.6;">{{weekday_label}}</span>\n      <span style="{{num_style}}">{{day_num}}</span>\n    </button>\n    {{/each}}\n  </div>\n  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;">\n    {{#each schedule.schedule.days}}\n    <div style="position:relative;height:{{cell_height_px}}px;border-left:1px solid rgba(128,128,128,0.15);">\n      {{#each bars}}\n      <button type="button" data-var="day={{date}}" title="{{bar_title}}" style="{{bar_style}}">{{bar_label}}</button>\n      {{/each}}\n    </div>\n    {{/each}}\n  </div>\n  {{/ifeq}}\n\n  {{#ifeq schedule.schedule.view day}}\n  {{#if schedule.schedule.day_detail}}\n  <div style="margin-top:4px;border-top:1px solid rgba(128,128,128,0.25);padding-top:8px;">\n    <div style="font-weight:600;font-size:0.85rem;margin-bottom:6px;">{{schedule.schedule.day_detail.title}}</div>\n    {{#each schedule.schedule.day_detail.appointments}}\n    <div style="display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n      <div style="min-width:52px;font-size:0.8rem;">{{time_label}}</div>\n      <div style="flex:1;font-size:0.8rem;">{{client_name}} \xb7 {{service_name}} ({{status}}{{#ifeq intake_label intake pending}} \xb7 intake pending{{/ifeq}})</div>\n      {{#ifeq status booked}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"confirmed"}\'>Confirm</button>\n      {{/ifeq}}\n      {{#ifeq status confirmed}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"completed"}\'>Done</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"no_show"}\'>No-show</button>\n      {{/ifeq}}\n      {{#ifeq status booked}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"cancelled"}\'>Cancel</button>\n      {{/ifeq}}\n      {{#ifeq status confirmed}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"cancelled"}\'>Cancel</button>\n      {{/ifeq}}\n    </div>\n    {{else}}\n    <p style="padding:8px 0;opacity:0.7;font-size:0.85rem;">No appointments this day.</p>\n    {{/each}}\n  </div>\n  {{/if}}\n  {{/ifeq}}\n\n  {{#if schedule.schedule.selected}}\n  <div style="margin-top:12px;border-top:1px solid rgba(128,128,128,0.25);padding-top:8px;">\n    <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:6px;">\n      <div style="font-weight:600;font-size:0.85rem;">{{schedule.schedule.selected.title}}</div>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-var="day=">\u2715</button>\n    </div>\n    {{#each schedule.schedule.selected.appointments}}\n    <div style="display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n      <div style="min-width:52px;font-size:0.8rem;">{{time_label}}</div>\n      <div style="flex:1;font-size:0.8rem;">{{client_name}} \xb7 {{service_name}} ({{status}}{{#ifeq intake_label intake pending}} \xb7 intake pending{{/ifeq}})</div>\n      {{#ifeq status booked}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"confirmed"}\'>Confirm</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"completed"}\'>Done</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"no_show"}\'>No-show</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"cancelled"}\'>Cancel</button>\n      {{/ifeq}}\n      {{#ifeq status confirmed}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"completed"}\'>Done</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"no_show"}\'>No-show</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body=\'{"status":"cancelled"}\'>Cancel</button>\n      {{/ifeq}}\n    </div>\n    {{else}}\n    <p style="padding:8px 0;opacity:0.7;font-size:0.85rem;">No appointments this day.</p>\n    {{/each}}\n  </div>\n  {{/if}}\n  {{else}}\n  <p style="padding:8px 0;opacity:0.7;">No booking provider yet \u2014 finish setup to see the calendar.</p>\n  {{/if}}\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">\n    <span class="trellis-widget-title">Timeline</span>\n    <div style="display:flex;gap:6px;">\n      <button type="button" class="trellis-btn trellis-btn-sm" data-refresh>\u21bb</button>\n    </div>\n  </div>\n\n  <details style="margin-bottom:8px;">\n    <summary style="cursor:pointer;font-size:0.8rem;opacity:0.8;">New timeline entry</summary>\n    <form data-form style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:8px;">\n      <input type="hidden" name="status" value="published">\n      <label style="font-size:0.75rem;">Title *<input name="title" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Company / project<input name="company_or_project" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Role<input name="role" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Era<input name="era" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Tagline<input name="tagline" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Tech stack (comma-separated)<input name="tech_stack" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">Start date (YYYY-MM-DD)<input name="start_date" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <label style="font-size:0.75rem;">End date (YYYY-MM-DD)<input name="end_date" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>\n      <div style="grid-column:1/-1;">\n        <label style="font-size:0.75rem;">Description<textarea name="description" rows="3" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></textarea></label>\n      </div>\n      <div style="grid-column:1/-1;">\n        <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/timeline-entries">Create entry</button>\n      </div>\n    </form>\n  </details>\n\n  {{#each entries.data}}\n  <div style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.12);">\n    <div style="display:flex;align-items:baseline;gap:8px;">\n      <strong style="font-size:0.9rem;">{{title}}</strong>\n      <span style="font-size:0.78rem;opacity:0.65;">{{era_label}}</span>\n    </div>\n    <div style="font-size:0.8rem;opacity:0.75;margin:2px 0 6px;">{{meta_label}}</div>\n    <div style="display:flex;gap:6px;flex-wrap:wrap;">\n      {{#ifeq status published}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body=\'{"status":"draft"}\'>Unpublish</button>\n      {{else}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body=\'{"status":"published"}\'>Publish</button>\n      {{/ifeq}}\n      {{#ifeq featured true}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body=\'{"featured":false}\'>Unfeature</button>\n      {{else}}\n      <button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body=\'{"featured":true}\'>Feature</button>\n      {{/ifeq}}\n      <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/timeline-entries/{{id}}" data-confirm="Delete this timeline entry?">Delete</button>\n    </div>\n  </div>\n  {{else}}\n  <p style="padding:8px 0;opacity:0.7;">No timeline entries yet.</p>\n  {{/each}}\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;">\n  <div style="display:flex;gap:8px;align-items:center;margin-bottom:6px;">\n    <span style="font-size:0.8rem;">Level:</span>\n    <select name="level" data-set="level" data-refresh style="font-size:0.8rem;padding:2px 4px;">\n      <option value="">All levels</option>\n      <option value="ERROR">Error</option>\n      <option value="WARNING">Warning</option>\n      <option value="INFO">Info</option>\n      <option value="DEBUG">Debug</option>\n    </select>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-refresh style="margin-left:auto;">\u21bb</button>\n    <span style="font-size:0.75rem;opacity:0.6;">{{logs.total}} entries</span>\n  </div>\n  <div style="flex:1;overflow-y:auto;font-family:monospace;font-size:0.78rem;line-height:1.4;white-space:pre-wrap;color:inherit;">\n    {{#each logs.logs}}\n    <div>{{line}}</div>\n    {{else}}\n    <div style="opacity:0.6;font-family:sans-serif;">No log entries.</div>\n    {{/each}}\n  </div>\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">\n    <span class="trellis-widget-title">\ud83c\udf10 Traffic Analytics</span>\n    <select name="days" data-set="days" data-refresh style="font-size:0.8rem;padding:2px 4px;">\n      <option value="7">Last 7 days</option>\n      <option value="30">Last 30 days</option>\n      <option value="90">Last 90 days</option>\n    </select>\n  </div>\n\n  <div data-tab="overview" class="trellis-btn trellis-btn-sm tab-button active" style="align-self:flex-start;margin-bottom:6px;">Overview</div>\n  <div data-tab="pages" class="trellis-btn trellis-btn-sm tab-button" style="align-self:flex-start;margin-bottom:6px;">Top Pages</div>\n  <div data-tab="referrers" class="trellis-btn trellis-btn-sm tab-button" style="align-self:flex-start;margin-bottom:6px;">Referrers</div>\n\n  <div data-tab-pane="overview" style="flex:1;overflow-y:auto;">\n    <div style="display:flex;gap:16px;margin-bottom:16px;flex-wrap:wrap;">\n      <div style="flex:1;min-width:120px;padding:12px;border:1px solid rgba(74,246,38,0.3);border-radius:4px;">\n        <div style="font-size:1.5rem;font-weight:bold;">{{summary.pageviews}}</div>\n        <div style="font-size:0.8rem;opacity:0.7;">Pageviews</div>\n      </div>\n      <div style="flex:1;min-width:120px;padding:12px;border:1px solid rgba(74,246,38,0.3);border-radius:4px;">\n        <div style="font-size:1.5rem;font-weight:bold;">{{summary.unique_sessions}}</div>\n        <div style="font-size:0.8rem;opacity:0.7;">Unique sessions</div>\n      </div>\n    </div>\n    {{#if summary.top_pages}}\n    <table class="data-table" style="width:100%;font-size:0.85rem;">\n      <thead><tr><th style="text-align:left;padding:4px 8px;">Page</th><th style="text-align:left;padding:4px 8px;">Views</th></tr></thead>\n      <tbody>\n      {{#each summary.top_pages}}\n      <tr><td style="padding:4px 8px;">{{page_slug}}</td><td style="padding:4px 8px;">{{views}}</td></tr>\n      {{/each}}\n      </tbody>\n    </table>\n    {{else}}\n    <p style="opacity:0.7;">No pageviews recorded in this window yet.</p>\n    {{/if}}\n  </div>\n\n  <div data-tab-pane="pages" style="flex:1;overflow-y:auto;display:none;">\n    {{#if pages.pages}}\n    <table class="data-table" style="width:100%;font-size:0.85rem;">\n      <thead><tr><th style="text-align:left;padding:4px 8px;">Page</th><th style="text-align:left;padding:4px 8px;">Views</th></tr></thead>\n      <tbody>\n      {{#each pages.pages}}\n      <tr><td style="padding:4px 8px;">{{page_slug}}</td><td style="padding:4px 8px;">{{views}}</td></tr>\n      {{/each}}\n      </tbody>\n    </table>\n    {{else}}\n    <p style="opacity:0.7;">No page data in this window.</p>\n    {{/if}}\n  </div>\n\n  <div data-tab-pane="referrers" style="flex:1;overflow-y:auto;display:none;">\n    {{#if referrers.referrers}}\n    <table class="data-table" style="width:100%;font-size:0.85rem;">\n      <thead><tr><th style="text-align:left;padding:4px 8px;">Referrer</th><th style="text-align:left;padding:4px 8px;">Count</th></tr></thead>\n      <tbody>\n      {{#each referrers.referrers}}\n      <tr><td style="padding:4px 8px;">{{#if referrer}}{{referrer}}{{else}}(direct){{/if}}</td><td style="padding:4px 8px;">{{count}}</td></tr>\n      {{/each}}\n      </tbody>\n    </table>\n    {{else}}\n    <p style="opacity:0.7;">No referrer data in this window.</p>\n    {{/if}}\n  </div>\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">\n    <span class="trellis-widget-title">/{{page}} sections</span>\n    <div style="display:flex;gap:6px;">\n      <button type="button" class="trellis-btn trellis-btn-sm" data-refresh>\u21bb</button>\n    </div>\n  </div>\n\n  <details style="margin-bottom:8px;">\n    <summary style="cursor:pointer;font-size:0.8rem;opacity:0.8;">+ Section</summary>\n    <form data-form style="margin-top:8px;">\n      <input name="id" type="text" placeholder="section-id (slug)" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;box-sizing:border-box;">\n      <div class="opa-rich-editor" data-rich-editor style="margin-bottom:6px;">\n        <div class="opa-rich-toolbar">\n          <button type="button" data-cmd="bold" title="Bold"><b>B</b></button>\n          <button type="button" data-cmd="italic" title="Italic"><i>I</i></button>\n          <button type="button" data-cmd="underline" title="Underline"><u>U</u></button>\n          <button type="button" data-cmd="formatBlock" data-value="h2" title="Heading">H2</button>\n          <button type="button" data-cmd="insertUnorderedList" title="List">\u2022\u2261</button>\n          <button type="button" data-cmd="formatBlock" data-value="blockquote" title="Quote">\u275d</button>\n          <button type="button" data-cmd="createLink" title="Link">\ud83d\udd17</button>\n        </div>\n        <div class="opa-rich-body" contenteditable="true" style="min-height:140px"></div>\n        <input type="hidden" name="html" value="">\n      </div>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/pages/{{page}}/sections">Add</button>\n    </form>\n  </details>\n\n  {{#each sections}}\n  <div style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <div style="display:flex;align-items:center;gap:8px;margin-bottom:4px;">\n      <span style="font-weight:600;font-size:0.8rem;opacity:0.8;">{{id}}</span>\n      <span style="flex:1;"></span>\n      <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/pages/{{page}}/sections/{{id}}" data-confirm="Delete section \'{{id}}\'?">Delete</button>\n    </div>\n    <div style="font-size:0.78rem;opacity:0.6;margin-bottom:4px;">{{preview}}</div>\n    <details>\n      <summary style="cursor:pointer;font-size:0.78rem;opacity:0.7;">Edit</summary>\n      <form data-form style="margin-top:6px;">\n        <div class="opa-rich-editor" data-rich-editor style="margin-bottom:6px;">\n          <div class="opa-rich-toolbar">\n            <button type="button" data-cmd="bold" title="Bold"><b>B</b></button>\n            <button type="button" data-cmd="italic" title="Italic"><i>I</i></button>\n            <button type="button" data-cmd="underline" title="Underline"><u>U</u></button>\n            <button type="button" data-cmd="formatBlock" data-value="h2" title="Heading">H2</button>\n            <button type="button" data-cmd="insertUnorderedList" title="List">\u2022\u2261</button>\n            <button type="button" data-cmd="formatBlock" data-value="blockquote" title="Quote">\u275d</button>\n            <button type="button" data-cmd="createLink" title="Link">\ud83d\udd17</button>\n          </div>\n          <div class="opa-rich-body" contenteditable="true" style="min-height:180px">{{{content.html}}}</div>\n          <input type="hidden" name="html" value="">\n        </div>\n        <div style="display:flex;gap:6px;margin-top:6px;">\n          <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-method="PUT" data-post="/admin/pages/{{page}}/sections/{{id}}">Save</button>\n        </div>\n      </form>\n    </details>\n  </div>\n  {{else}}\n  <p style="padding:12px 0;opacity:0.7;font-size:0.85rem;">No editable sections on this page.</p>\n  {{/each}}\n</div>\n','<div data-detail-scope style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div class="trellis-widget-header"><span>\ud83e\udd1d REPUTATION &amp; TRUST</span></div>\n  <div style="display:flex;gap:4px;padding:8px 16px 0;">\n    <button type="button" class="tab-button active" data-tab="rep">My Reputation</button>\n    <button type="button" class="tab-button" data-tab="rels">Trust Relationships</button>\n    <button type="button" class="tab-button" data-tab="mesh">Mesh Trust</button>\n    <button type="button" class="tab-button" data-tab="establish">Establish Trust</button>\n  </div>\n  <div style="flex:1;overflow-y:auto;padding:16px;">\n\n    <div data-tab-pane="rep">\n      <div style="display:flex;gap:16px;margin-bottom:16px;flex-wrap:wrap;">\n        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">\n          <div style="font-size:1.6rem;font-weight:bold;">{{rep.reputation_score}}</div>\n          <div class="content-item-meta">Reputation</div>\n        </div>\n        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">\n          <div style="font-size:1.6rem;font-weight:bold;">{{rep.access_level}}</div>\n          <div class="content-item-meta">Access Tier</div>\n        </div>\n        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">\n          <div style="font-size:1.6rem;font-weight:bold;">{{#ifeq rep.can_access_p2p true}}Yes{{else}}No{{/ifeq}}</div>\n          <div class="content-item-meta">P2P Access</div>\n        </div>\n        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">\n          <div style="font-size:1.6rem;font-weight:bold;">{{rep.activity_status}}</div>\n          <div class="content-item-meta">Activity</div>\n        </div>\n      </div>\n\n      <table class="data-table" style="margin-bottom:12px;">\n        {{#each rep.stats_rows}}<tr><td>{{label}}</td><td>{{value}}</td></tr>{{/each}}\n      </table>\n\n      <button type="button" class="trellis-btn trellis-btn-sm" data-detail="/reputation/token">Generate reputation token</button>\n      <div data-detail-out style="margin-top:10px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;display:none;"></div>\n\n      <h4 style="margin-top:20px;">Recent history</h4>\n      <table class="data-table">\n        <tr><th>When</th><th>Change</th><th>Reason</th><th>New score</th></tr>\n        {{#each hist.data}}\n        <tr><td>{{created_at}}</td><td>{{score_change}}</td><td>{{reason}}</td><td>{{new_score}}</td></tr>\n        {{else}}\n        <tr><td colspan="4" class="content-item-meta">No history yet.</td></tr>\n        {{/each}}\n      </table>\n    </div>\n\n    <div data-tab-pane="rels" style="display:none;">\n      <table class="data-table">\n        <tr><th>Peer</th><th>Trust level</th><th>Established</th><th></th></tr>\n        {{#each rels.data}}\n        <tr>\n          <td>{{peer_name}}</td>\n          <td>{{trust_label}}</td>\n          <td>{{established_at}}</td>\n          <td><button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/trust/{{id}}" data-confirm="Revoke this trust relationship?">Revoke</button></td>\n        </tr>\n        {{else}}\n        <tr><td colspan="4" class="content-item-meta">No trust relationships yet.</td></tr>\n        {{/each}}\n      </table>\n    </div>\n\n    <div data-tab-pane="mesh" style="display:none;">\n      <p class="content-item-meta">{{nodes.trusted_count}} of {{nodes.total}} peer(s) trusted. Trust is automatic once a peer\'s reputation estimation exceeds 5.0; the control plane is trusted by default.</p>\n      <table class="data-table">\n        <tr><th>Peer</th><th>Address</th><th>Estimation</th><th>Trust</th><th>Source</th><th>Trusted peers</th><th>Status</th><th></th></tr>\n        {{#each nodes.nodes}}\n        <tr>\n          <td>{{display_name}}</td>\n          <td>{{address_label}}</td>\n          <td>{{reputation_score}}</td>\n          <td>{{#if display_trust_label}}{{display_trust_label}}{{else}}\u2014{{/if}}</td>\n          <td>{{source_label}}</td>\n          <td>{{trusted_peers_count}}</td>\n          <td>{{status}}</td>\n          <td>\n            {{#if can_toggle}}\n              {{#ifeq trusted true}}\n              <button type="button" class="tab-button" data-method="PUT" data-body=\'{"trusted":false}\' data-post="{{toggle_url}}">Revoke</button>\n              {{else}}\n              <button type="button" class="tab-button" data-method="PUT" data-body=\'{"trusted":true}\' data-post="{{toggle_url}}">Trust</button>\n              {{/ifeq}}\n            {{/if}}\n          </td>\n        </tr>\n        {{/each}}\n      </table>\n    </div>\n\n    <div data-tab-pane="establish" style="display:none;">\n      <p class="content-item-meta">Enter a peer\'s user ID and the reputation token they shared with you. Both parties must have a reputation of at least 10.0.</p>\n      <form data-form style="max-width:520px;display:flex;flex-direction:column;gap:10px;">\n        <label style="font-size:0.8rem;">Peer user ID<input name="peer_id" type="number" class="form-input" placeholder="Peer user ID" style="width:100%;"></label>\n        <label style="font-size:0.8rem;">Peer reputation token<textarea name="peer_reputation_token" class="form-input" rows="3" placeholder="Peer reputation token" style="width:100%;"></textarea></label>\n        <div><button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/trust/establish">Establish trust</button></div>\n      </form>\n    </div>\n\n  </div>\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div style="display:flex;gap:4px;padding:8px 16px 0;flex-wrap:wrap;">\n    <button type="button" class="tab-button active" data-tab="messages">Messages</button>\n    <button type="button" class="tab-button" data-tab="comments">Comments</button>\n    <button type="button" class="tab-button" data-tab="subs">Subscribers</button>\n    <button type="button" class="tab-button" data-tab="fans">Fans</button>\n    <button type="button" class="tab-button" data-tab="groups">Fan groups</button>\n  </div>\n  <div style="flex:1;overflow-y:auto;padding:16px;">\n\n    <div data-tab-pane="messages">\n      <select data-set="mstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">\n        <option value="new">New</option>\n        <option value="read">Read</option>\n        <option value="archived">Archived</option>\n        <option value="">All</option>\n      </select>\n      <p class="messages-count">{{msg.total}} message(s)</p>\n      {{#each msg.data}}\n      <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n        <div style="display:flex;justify-content:space-between;gap:8px;">\n          <strong>{{name}} &lt;{{email}}&gt;</strong>\n          <span>{{subject}}</span>\n        </div>\n        <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>\n        <div style="display:flex;gap:6px;flex-wrap:wrap;">\n          {{#ifeq status new}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"read"}\' data-post="/admin/messages/{{id}}/status">Mark read</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"archived"}\' data-post="/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}\n          {{#ifeq status read}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"new"}\' data-post="/admin/messages/{{id}}/status">Mark new</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"archived"}\' data-post="/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}\n          {{#ifeq status archived}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"new"}\' data-post="/admin/messages/{{id}}/status">Mark new</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"read"}\' data-post="/admin/messages/{{id}}/status">Mark read</button>{{/ifeq}}\n        </div>\n      </div>\n      {{else}}\n      <p class="messages-empty">No messages.</p>\n      {{/each}}\n    </div>\n\n    <div data-tab-pane="comments" style="display:none;">\n      <select data-set="cstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">\n        <option value="pending">Pending</option>\n        <option value="approved">Approved</option>\n        <option value="rejected">Rejected</option>\n        <option value="spam">Spam</option>\n        <option value="">All</option>\n      </select>\n      <p class="messages-count">{{com.total}} comment(s)</p>\n      {{#each com.data}}\n      <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n        <div style="display:flex;justify-content:space-between;gap:8px;">\n          <strong>{{author_name}} on {{collection}}/{{slug}}</strong>\n          <span class="comment-date">{{date_label}}</span>\n        </div>\n        <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>\n        <div style="display:flex;gap:6px;flex-wrap:wrap;">\n          {{#ifeq status approved}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"approved"}\' data-post="/admin/comments/{{id}}/status">Approve</button>{{/ifeq}}\n          {{#ifeq status rejected}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"rejected"}\' data-post="/admin/comments/{{id}}/status">Reject</button>{{/ifeq}}\n          {{#ifeq status spam}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"spam"}\' data-post="/admin/comments/{{id}}/status">Spam</button>{{/ifeq}}\n          <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/comments/{{id}}" data-confirm="Delete this comment?">Delete</button>\n        </div>\n      </div>\n      {{else}}\n      <p class="messages-empty">No comments.</p>\n      {{/each}}\n    </div>\n\n    <div data-tab-pane="subs" style="display:none;">\n      <p class="messages-count">{{subs.subscribers.length}} subscriber(s)</p>\n      {{#each subs.subscribers}}\n      <div style="padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n        <strong>{{email}}</strong>\n        <span> {{name}} \xb7 {{date_label}}</span>\n      </div>\n      {{else}}\n      <p class="messages-empty">No subscribers yet.</p>\n      {{/each}}\n    </div>\n\n    <div data-tab-pane="fans" style="display:none;">\n      <div style="display:flex;gap:6px;padding:4px 0 8px;">\n        <input data-set="fq" data-refresh placeholder="Search fans\u2026" value="" style="flex:1;padding:5px 8px;font-size:0.8rem;">\n      </div>\n      <p class="messages-count">{{fans.data.length}} fan(s)</p>\n      {{#each fans.data}}\n      <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n        <div style="display:flex;justify-content:space-between;gap:8px;">\n          <strong>{{name}} &lt;{{email}}&gt;</strong>\n          <span class="messages-count">{{#ifeq is_subscribed 1}}subscribed{{else}}unsubscribed{{/ifeq}}</span>\n        </div>\n        <p style="margin:6px 0;">{{city}} \xb7 joined {{joined_label}}</p>\n        <div style="display:flex;gap:6px;">\n          {{#ifeq is_subscribed 1}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"is_subscribed":false}\' data-post="/admin/fans/{{id}}">Unsubscribe</button>{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"is_subscribed":true}\' data-post="/admin/fans/{{id}}">Subscribe</button>{{/ifeq}}\n          <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/fans/{{id}}" data-confirm="Delete this fan?">Delete</button>\n        </div>\n      </div>\n      {{else}}\n      <p class="messages-empty">No fans found.</p>\n      {{/each}}\n    </div>\n\n    <div data-tab-pane="groups" style="display:none;">\n      <form data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">\n        <input name="name" placeholder="Group name" required style="flex:2;padding:5px 8px;font-size:0.8rem;">\n        <input name="description" placeholder="Description (optional)" style="flex:3;padding:5px 8px;font-size:0.8rem;">\n        <input name="status" type="hidden" value="active">\n        <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/fan-groups">Create</button>\n      </form>\n      {{#each groups.data}}\n      <div style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n        <div style="display:flex;justify-content:space-between;">\n          <strong>{{name}}</strong>\n          <span class="messages-count">{{member_count}} members</span>\n        </div>\n        <div class="messages-row-meta">{{slug}} \xb7 {{status}} \xb7 {{description}}</div>\n        <div style="display:flex;gap:6px;margin-top:6px;">\n          {{#ifeq status active}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"archived"}\' data-post="/admin/fan-groups/{{id}}">Archive</button>{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"active"}\' data-post="/admin/fan-groups/{{id}}">Activate</button>{{/ifeq}}\n          <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/fan-groups/{{id}}" data-confirm="Delete this fan group?">Delete</button>\n        </div>\n      </div>\n      {{else}}\n      <p class="messages-empty">No fan groups yet.</p>\n      {{/each}}\n    </div>\n\n  </div>\n</div>\n','<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div style="display:flex;gap:4px;padding:8px 16px 0;flex-wrap:wrap;">\n    <button type="button" class="tab-button active" data-tab="browse">Browse</button>\n    <button type="button" class="tab-button" data-tab="search">Search</button>\n    <button type="button" class="tab-button" data-tab="trending">Trending</button>\n    <button type="button" class="tab-button" data-tab="upload">Upload</button>\n    <button type="button" class="tab-button" data-tab="groups">Groups</button>\n  </div>\n  <div style="flex:1;overflow-y:auto;padding:16px;">\n\n    <div data-tab-pane="browse">\n      <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;">\n        {{#each browse.data}}\n        <div class="content-item">\n          <div class="content-item-title">{{name}}</div>\n          <div class="content-item-meta">{{type}} \xb7 \u2605 {{rating}} \xb7 {{download_count}} downloads</div>\n          {{#if license}}<div class="content-item-meta">License: {{license}}</div>{{/if}}\n          <div class="content-item-meta">{{size_label}} \xb7 {{tags_label}} \xb7 {{created_label}}</div>\n          <div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap;">\n            <button type="button" class="trellis-btn trellis-btn-sm" data-download="/digital-commons/resources/{{id}}/download" data-download-as="{{name}}">\u2b07</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-prompt="Rate 1\u20135:" data-prompt-field="rating" data-post="/digital-commons/resources/{{id}}/rate">\u2605</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-post="/digital-commons/resources/{{id}}/share">\ud83d\udce1</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/digital-commons/resources/{{id}}" data-confirm="Delete &quot;{{name}}&quot;?">\ud83d\uddd1\ufe0f</button>\n          </div>\n        </div>\n        {{else}}\n        <p class="content-item-meta">No resources yet.</p>\n        {{/each}}\n      </div>\n    </div>\n\n    <div data-tab-pane="search" style="display:none;">\n      <div style="display:flex;gap:8px;margin-bottom:12px;flex-wrap:wrap;">\n        <input data-set="sq" data-refresh placeholder="Search\u2026" style="flex:1;min-width:140px;padding:6px 8px;font-size:0.85rem;">\n        <input data-set="stype" data-refresh placeholder="type (image, document\u2026)" style="width:160px;padding:6px 8px;font-size:0.85rem;">\n        <input data-set="stags" data-refresh placeholder="tags (comma-sep)" style="width:160px;padding:6px 8px;font-size:0.85rem;">\n      </div>\n      <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;">\n        {{#each search.results}}\n        <div class="content-item">\n          <div class="content-item-title">{{name}}</div>\n          <div class="content-item-meta">{{type}} \xb7 \u2605 {{rating}} \xb7 {{download_count}} downloads</div>\n          {{#if license}}<div class="content-item-meta">License: {{license}}</div>{{/if}}\n          <div class="content-item-meta">{{size_label}} \xb7 {{tags_label}} \xb7 {{created_label}}</div>\n          <div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap;">\n            <button type="button" class="trellis-btn trellis-btn-sm" data-download="/digital-commons/resources/{{id}}/download" data-download-as="{{name}}">\u2b07</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-prompt="Rate 1\u20135:" data-prompt-field="rating" data-post="/digital-commons/resources/{{id}}/rate">\u2605</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-post="/digital-commons/resources/{{id}}/share">\ud83d\udce1</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/digital-commons/resources/{{id}}" data-confirm="Delete &quot;{{name}}&quot;?">\ud83d\uddd1\ufe0f</button>\n          </div>\n        </div>\n        {{else}}\n        <p class="content-item-meta">No results.</p>\n        {{/each}}\n      </div>\n    </div>\n\n    <div data-tab-pane="trending" style="display:none;">\n      <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;">\n        {{#each trending.trending}}\n        <div class="content-item">\n          <div class="content-item-title">{{name}}</div>\n          <div class="content-item-meta">{{type}} \xb7 \u2605 {{rating}} \xb7 {{download_count}} downloads</div>\n          {{#if license}}<div class="content-item-meta">License: {{license}}</div>{{/if}}\n          <div class="content-item-meta">{{size_label}} \xb7 {{tags_label}} \xb7 {{created_label}}</div>\n          <div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap;">\n            <button type="button" class="trellis-btn trellis-btn-sm" data-download="/digital-commons/resources/{{id}}/download" data-download-as="{{name}}">\u2b07</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-prompt="Rate 1\u20135:" data-prompt-field="rating" data-post="/digital-commons/resources/{{id}}/rate">\u2605</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-post="/digital-commons/resources/{{id}}/share">\ud83d\udce1</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/digital-commons/resources/{{id}}" data-confirm="Delete &quot;{{name}}&quot;?">\ud83d\uddd1\ufe0f</button>\n          </div>\n        </div>\n        {{else}}\n        <p class="content-item-meta">Nothing trending in the last 7 days.</p>\n        {{/each}}\n      </div>\n    </div>\n\n    <div data-tab-pane="upload" style="display:none;">\n      <form data-form style="max-width:520px;display:flex;flex-direction:column;gap:10px;">\n        <label style="font-size:0.8rem;">Name<input name="name" class="form-input" placeholder="Resource name" required style="width:100%;"></label>\n        <label style="font-size:0.8rem;">Type<select name="type" class="form-select" style="width:100%;">\n          <option value="document">document</option><option value="image">image</option><option value="video">video</option>\n          <option value="audio">audio</option><option value="dataset">dataset</option><option value="code">code</option><option value="other">other</option>\n        </select></label>\n        <label style="font-size:0.8rem;">Description<textarea name="description" class="form-input" rows="3" style="width:100%;"></textarea></label>\n        <label style="font-size:0.8rem;">License<input name="license" class="form-input" placeholder="MIT, CC-BY\u2026" style="width:100%;"></label>\n        <label style="font-size:0.8rem;">Tags<input name="tags" class="form-input" placeholder="comma-separated" style="width:100%;"></label>\n        <label style="font-size:0.8rem;">Group<select name="group" class="form-select" style="width:100%;">\n          <option value="">\u2014 none \u2014</option>\n          {{#each groups.groups}}<option value="{{slug}}">{{name}}</option>{{/each}}\n        </select></label>\n        <label style="font-size:0.8rem;">Visibility<select name="permission_level" class="form-select" style="width:100%;">\n          <option value="public">public</option><option value="private">private</option><option value="collaborative">collaborative</option>\n        </select></label>\n        <label style="font-size:0.8rem;">File<input name="file" type="file" class="form-input" style="width:100%;"></label>\n        <div><button type="button" class="trellis-btn trellis-btn-sm" data-upload="/digital-commons/resources">Create resource + upload</button></div>\n      </form>\n    </div>\n\n    <div data-tab-pane="groups" style="display:none;">\n      <form data-form data-collect data-post="/digital-commons/groups" style="display:flex;gap:6px;margin-bottom:14px;flex-wrap:wrap;">\n        <input name="name" placeholder="New group name *" required style="flex:2;min-width:160px;padding:6px 8px;font-size:0.85rem;">\n        <input name="description" placeholder="Description (optional)" style="flex:3;min-width:200px;padding:6px 8px;font-size:0.85rem;">\n        <button type="button" class="trellis-btn trellis-btn-sm">Create group</button>\n      </form>\n      {{#each groups.groups}}\n      <div class="content-item" style="margin-bottom:10px;">\n        <div class="content-item-title">\ud83d\udc65 {{name}}</div>\n        <div class="content-item-meta">{{member_count}} member{{#if member_count}}s{{/if}} \xb7 {{resource_count}} resource{{#if resource_count}}s{{/if}}{{#if description}} \xb7 {{description}}{{/if}}</div>\n        <div style="display:flex;gap:8px;margin-top:6px;align-items:center;">\n          <button type="button" class="trellis-btn trellis-btn-sm" data-post="/digital-commons/groups/{{slug}}/join" data-method="POST" data-refresh>Join</button>\n          <button type="button" class="trellis-btn trellis-btn-sm" data-post="/digital-commons/groups/{{slug}}/leave" data-method="POST" data-refresh>Leave</button>\n        </div>\n      </div>\n      {{else}}\n      <p class="content-item-meta">No commons groups yet.</p>\n      {{/each}}\n    </div>\n\n  </div>\n</div>\n','<div style="font-size:0.85rem;">\n  <h4 class="village-subhead">Node admin \u2014 {{nodes.nodes.length}} node(s)</h4>\n  {{#each nodes.nodes}}\n  <div class="village-card" style="margin-bottom:12px;">\n    <div style="display:flex;justify-content:space-between;align-items:center;">\n      <span>{{display_name}} \u2014 {{address}}</span>\n      <span class="village-chip">{{status}}</span>\n    </div>\n\n    <h5 class="village-subhead" style="margin-top:10px;">Traffic (24h)</h5>\n    <div class="village-stats">\n      <span class="village-chip">requests: {{traffic.requests}}</span>\n      <span class="village-chip">visitors: {{traffic.visitors}}</span>\n      <span class="village-chip">bandwidth: {{traffic.bandwidth}}</span>\n      <span class="village-chip">errors: {{traffic.errors}}</span>\n    </div>\n    {{#each traffic.pages}}\n    <div class="village-hint" style="margin-top:4px;">\u2022 {{label}} \u2014 {{count}}</div>\n    {{/each}}\n\n    <h5 class="village-subhead" style="margin-top:10px;">Node users</h5>\n    {{#if users_available}}\n      {{#each users}}\n      <div style="display:flex;gap:8px;align-items:center;padding:2px 0;">\n        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>\n        <select class="form-select" style="width:auto;" data-method="PUT" data-change-field="role" data-change-post="{{proxy}}users/{{id}}/role">\n          {{#each role_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{value}}</option>{{/each}}\n        </select>\n      </div>\n      {{else}}\n      <p class="village-hint">No users.</p>\n      {{/each}}\n      {{#if users_overflow}}<p class="village-hint">\u2026and {{users_overflow}} more</p>{{/if}}\n    {{else}}\n      <p class="village-hint">User admin unavailable on this node.</p>\n    {{/if}}\n\n    {{#if village}}\n    <h5 class="village-subhead" style="margin-top:10px;">Village</h5>\n    <div class="village-stats">\n      <span class="village-chip">village: {{village.name}}</span>\n      <span class="village-chip">hosted: {{#if village.hosted}}yes{{else}}no{{/if}}</span>\n      <span class="village-chip">members: {{village.member_count}}</span>\n      {{#if village.geo_label}}<span class="village-chip">geo: {{village.geo_label}}</span>{{/if}}\n    </div>\n    <div style="margin-top:6px;">\n      {{#each village.vitals}}\n      <div style="display:flex;align-items:center;gap:6px;">\n        <span style="width:52px;" class="village-hint">{{key}}</span>\n        <div style="flex:1;background:#3a3f44;border-radius:3px;height:8px;overflow:hidden;">\n          <div style="height:8px;border-radius:3px;width:{{pct}}%;background:{{color}};"></div>\n        </div>\n      </div>\n      {{/each}}\n    </div>\n\n    {{#if village.members}}\n    <h5 class="village-subhead" style="margin-top:10px;">Village members ({{village.members.length}})</h5>\n    {{#each village.members}}\n    <div style="display:flex;gap:8px;align-items:center;padding:2px 0;">\n      <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>\n      <select class="form-select" style="width:auto;" data-method="POST" data-change-field="role" data-change-post="{{proxy}}village/role/{{user_id}}">\n        {{#each role_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{value}}</option>{{/each}}\n      </select>\n    </div>\n    {{/each}}\n    {{/if}}\n\n    {{#if village.petitions}}\n    <h5 class="village-subhead" style="margin-top:10px;">Pending petitions ({{village.petitions.length}})</h5>\n    {{#each village.petitions}}\n    <div style="display:flex;gap:6px;align-items:center;padding:2px 0;">\n      <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>\n      <button type="button" class="village-btn" data-post="{{proxy}}village/petitions/{{id}}/approve">\u2713</button>\n      <button type="button" class="village-btn" data-post="{{proxy}}village/petitions/{{id}}/deny">\u2717</button>\n    </div>\n    {{/each}}\n    {{/if}}\n\n    <div style="margin-top:8px;display:flex;gap:6px;flex-wrap:wrap;">\n      {{#ifeq village.hosted true}}{{else}}<button type="button" class="village-btn" data-post="{{proxy}}village/host" data-body=\'{"hosted":true}\'>Host village</button>{{/ifeq}}\n      {{#ifeq village.hosted true}}<button type="button" class="village-btn" data-post="{{proxy}}village/host" data-body=\'{"hosted":false}\'>Unhost village</button>{{/ifeq}}\n      <button type="button" class="village-btn" data-prompt="Invite village member by email:" data-prompt-field="email" data-post="{{proxy}}village/invite">Invite</button>\n      <button type="button" class="village-btn" data-confirm="Reset the village geomap?" data-post="{{proxy}}village/reset" data-body=\'{"confirm":"reset-geomap"}\'>Reset geomap</button>\n      <button type="button" class="village-btn" data-confirm="Reseed the village world?" data-post="{{proxy}}village/reseed" data-body=\'{"confirm":"reseed-world"}\'>Reseed world</button>\n    </div>\n    {{/if}}\n  </div>\n  {{else}}\n  <p class="village-hint">No nodes have enabled remote administration.</p>\n  {{/each}}\n</div>\n','<div style="display:flex;gap:12px;margin-bottom:12px;flex-wrap:wrap;">\n  <div class="content-item" style="flex:1;min-width:90px;text-align:center;">\n    <div style="font-size:1.4rem;font-weight:bold;">{{diag.summary.pass}}</div>\n    <div class="content-item-meta">Pass</div>\n  </div>\n  <div class="content-item" style="flex:1;min-width:90px;text-align:center;">\n    <div style="font-size:1.4rem;font-weight:bold;">{{diag.summary.warn}}</div>\n    <div class="content-item-meta">Warn</div>\n  </div>\n  <div class="content-item" style="flex:1;min-width:90px;text-align:center;">\n    <div style="font-size:1.4rem;font-weight:bold;">{{diag.summary.fail}}</div>\n    <div class="content-item-meta">Fail</div>\n  </div>\n</div>\n{{#if diag.ran_at}}\n<div class="content-item-meta" style="margin-bottom:8px;">Ran {{diag.ran_at}}{{#if diag.node}} \xb7 {{diag.node}}{{/if}}</div>\n{{/if}}\n\n<div class="diagnostics-section-label" style="margin:12px 0 6px;">SERVER CHECKS</div>\n{{#each diag.checks}}\n<div class="diagnostics-check diagnostics-{{status}}">\n  <span class="diagnostics-name">{{name}}</span>\n  <span class="diagnostics-detail">{{detail}}</span>\n</div>\n{{else}}\n<div class="content-item-meta">No check results \u2014 admin role required or checks unavailable.</div>\n{{/each}}\n\n<div class="diagnostics-section-label" style="margin:16px 0 6px;">WIDGET CHANNELS</div>\n<div data-probe-url="/profile" data-probe-label="Profile">\u2026</div>\n<div data-probe-url="/page-config" data-probe-label="Page config">\u2026</div>\n<div data-probe-url="/rendering-config" data-probe-label="Rendering config">\u2026</div>\n<div data-probe-url="/stats" data-probe-label="Site stats">\u2026</div>\n<div data-probe-url="/users" data-probe-label="User management">\u2026</div>\n<div data-probe-url="/assets/user" data-probe-label="Media library">\u2026</div>\n<div data-probe-url="/content/blog" data-probe-label="Blog">\u2026</div>\n<div data-probe-url="/content/projects" data-probe-label="Projects">\u2026</div>\n<div data-probe-url="/content/events" data-probe-label="Events">\u2026</div>\n<div data-probe-url="/content/gallery" data-probe-label="Media gallery">\u2026</div>\n<div data-probe-url="/content/merch" data-probe-label="Merch">\u2026</div>\n<div data-probe-url="/content/statuses" data-probe-label="Statuses">\u2026</div>\n<div data-probe-url="/content/songs" data-probe-label="Music library">\u2026</div>\n<div data-probe-url="/content/venues" data-probe-label="Venues">\u2026</div>\n<div data-probe-url="/content/timeline" data-probe-label="Timeline">\u2026</div>\n<div data-probe-url="/admin/series" data-probe-label="Series">\u2026</div>\n<div data-probe-url="/admin/comments" data-probe-label="Comments">\u2026</div>\n<div data-probe-url="/admin/messages" data-probe-label="Messages">\u2026</div>\n<div data-probe-url="/admin/fans" data-probe-label="Fans">\u2026</div>\n<div data-probe-url="/admin/fan-groups" data-probe-label="Fan groups">\u2026</div>\n<div data-probe-url="/admin/newsletter-subscribers" data-probe-label="Newsletter">\u2026</div>\n<div data-probe-url="/admin/merch-sales" data-probe-label="Merch sales">\u2026</div>\n<div data-probe-url="/admin/donations" data-probe-label="Donations">\u2026</div>\n<div data-probe-url="/admin/payment-settings" data-probe-label="Payment settings">\u2026</div>\n<div data-probe-url="/admin/website-requests" data-probe-label="Website requests">\u2026</div>\n<div data-probe-url="/admin/site-config" data-probe-label="Site config">\u2026</div>\n<div data-probe-url="/admin/analytics/summary" data-probe-label="Analytics">\u2026</div>\n<div data-probe-url="/dashboard/logs" data-probe-label="Log viewer">\u2026</div>\n<div data-probe-url="/support/tickets" data-probe-label="Support tickets">\u2026</div>\n<div data-probe-url="/admin/nodes" data-probe-label="Node monitor">\u2026</div>\n<div data-probe-url="/admin/nodes/metrics/summary" data-probe-label="Node metrics">\u2026</div>\n<div data-probe-url="/reputation/token" data-probe-label="Reputation">\u2026</div>\n<div data-probe-url="/digital-commons/resources" data-probe-label="Digital commons">\u2026</div>\n<div data-probe-url="/admin/diagnostics" data-probe-label="Diagnostics">\u2026</div>\n','<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">\n  <button type="button" class="tab-button active" data-tab="board">Board</button>\n  <button type="button" class="tab-button" data-tab="start">Start Instance</button>\n</div>\n\n<div data-tab-pane="board">\n  {{#each board}}\n  <div class="content-item" style="margin-bottom:10px;">\n    <div class="content-item-title">{{name}} <span class="content-item-meta">({{key}})</span></div>\n    <div style="display:flex;flex-wrap:wrap;gap:4px;margin:6px 0 8px;">\n      {{#each stages}}\n      <span class="wf-stage{{#ifeq terminal true}} wf-stage-terminal{{/ifeq}}" style="font-size:0.72rem;padding:2px 8px;border-radius:10px;border:1px solid rgba(128,128,128,0.35);opacity:{{#ifeq terminal true}}0.75{{else}}1{{/ifeq}};">{{label}}</span>\n      {{/each}}\n    </div>\n    {{#each instances}}\n    <div style="border-left:3px solid rgba(90,140,90,0.6);padding:4px 8px;margin:4px 0;background:rgba(255,255,255,0.03);">\n      <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">\n        <strong>#{{id}}</strong>\n        <span class="content-item-meta">{{subject_type}}{{#if subject_id}} \xb7 {{subject_id}}{{/if}}</span>\n        <span class="wf-stage" style="font-size:0.72rem;padding:2px 8px;border-radius:10px;border:1px solid rgba(90,140,220,0.5);">{{stage_label}}</span>\n        <span class="content-item-meta">{{updated_at}}</span>\n      </div>\n      <div style="display:flex;gap:4px;margin-top:4px;flex-wrap:wrap;">\n        {{#each allowed_targets}}\n        <button type="button" class="tab-button" style="font-size:0.72rem;"\n          data-post="/workflows/instances/{{id}}/transition"\n          data-body=\'{"to":"{{to}}"}\'\n          data-prompt="Note (optional)"\n          data-prompt-field="note"\n          data-confirm="Move to {{label}}?">\u2192 {{label}}</button>\n        {{else}}\n        <span class="content-item-meta" style="font-size:0.72rem;">no actions available to you</span>\n        {{/each}}\n        <button type="button" class="tab-button" style="font-size:0.72rem;opacity:0.7;"\n          data-detail="/workflows/instances/{{id}}"\n          data-detail-out="wf-detail-{{id}}">history</button>\n      </div>\n      <div data-detail-scope data-detail-out="wf-detail-{{id}}" style="margin-top:4px;"></div>\n    </div>\n    {{else}}\n    <div class="content-item-meta" style="font-size:0.8rem;">No active instances.</div>\n    {{/each}}\n  </div>\n  {{else}}\n  <div class="content-item-meta">No workflow definitions yet.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="start" style="display:none;">\n  <form data-form data-post="/workflows/instances" data-collect style="display:grid;gap:8px;max-width:520px;">\n    <label>Pipeline\n      <select name="workflow" required>\n        {{#each board}}<option value="{{key}}">{{name}}</option>{{/each}}\n      </select>\n    </label>\n    <label>Subject type <input name="subject_type" value="generic" /></label>\n    <label>Subject ID <input name="subject_id" /></label>\n    <button type="submit" class="tab-button">Start instance</button>\n  </form>\n</div>\n','<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">\n  <button type="button" class="tab-button active" data-tab="assets">Assets</button>\n  <button type="button" class="tab-button" data-tab="book">Book</button>\n  <button type="button" class="tab-button" data-tab="roster">Roster</button>\n</div>\n\n<div data-tab-pane="assets">\n  <table class="data-table" style="width:100%;font-size:0.85rem;">\n    <thead><tr style="text-align:left;opacity:0.7;">\n      <th style="padding:4px 6px;">Asset</th><th style="padding:4px 6px;">Kind</th>\n      <th style="padding:4px 6px;">Buffer</th><th style="padding:4px 6px;">Cap</th>\n    </tr></thead>\n    <tbody>\n      {{#each assets}}\n      <tr style="border-top:1px solid rgba(128,128,128,0.12);">\n        <td style="padding:6px;">{{name}} <span class="content-item-meta">({{key}})</span></td>\n        <td style="padding:6px;">{{kind}}</td>\n        <td style="padding:6px;">{{buffer_min}}m</td>\n        <td style="padding:6px;">{{capacity}}</td>\n      </tr>\n      {{else}}<tr><td colspan="4" style="padding:12px;opacity:0.7;">No assets defined.</td></tr>{{/each}}\n    </tbody>\n  </table>\n  <h4 style="margin-top:14px;">Upcoming bookings</h4>\n  {{#each bookings}}\n  <div class="content-item" style="margin-bottom:4px;">\n    <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">\n      <strong>#{{id}}</strong>\n      <span>{{starts_at}} \u2192 {{ends_at}}</span>\n      <span class="content-item-meta">{{holder_label}}{{#if note}} \xb7 {{note}}{{/if}}</span>\n      <span class="wf-stage" style="font-size:0.72rem;padding:1px 8px;border-radius:10px;border:1px solid rgba(128,128,128,0.4);">{{status}}</span>\n      {{#ifeq status confirmed}}\n      <button type="button" class="tab-button" style="font-size:0.72rem;"\n        data-method="DELETE" data-post="/schedule/bookings/{{id}}"\n        data-confirm="Cancel booking #{{id}}?">cancel</button>\n      {{/ifeq}}\n    </div>\n  </div>\n  {{else}}<div class="content-item-meta">No bookings.</div>{{/each}}\n</div>\n\n<div data-tab-pane="book" style="display:none;">\n  <form data-form data-post="/schedule/bookings" data-collect style="display:grid;gap:8px;max-width:480px;">\n    <label>Asset\n      <select name="asset" required>\n        {{#each assets}}<option value="{{key}}">{{name}}</option>{{/each}}\n      </select>\n    </label>\n    <label>Starts <input name="starts_at" type="datetime-local" required /></label>\n    <label>Ends <input name="ends_at" type="datetime-local" required /></label>\n    <label>Note <input name="note" /></label>\n    <label>Reference type <input name="ref_type" placeholder="job / booking / shift\u2026" /></label>\n    <label>Reference ID <input name="ref_id" /></label>\n    <button type="submit" class="tab-button">Book asset</button>\n  </form>\n  <div class="content-item-meta" style="margin-top:6px;">Times are interpreted in your local timezone.</div>\n</div>\n\n<div data-tab-pane="roster" style="display:none;">\n  <form data-form data-post="/schedule/shifts" data-collect style="display:grid;gap:8px;max-width:480px;margin-bottom:14px;">\n    <label>Role <input name="role" placeholder="clerk / driver / guide\u2026" /></label>\n    <label>Label <input name="label" placeholder="optional name" /></label>\n    <label>Starts <input name="starts_at" type="datetime-local" required /></label>\n    <label>Ends <input name="ends_at" type="datetime-local" required /></label>\n    <label>Note <input name="note" /></label>\n    <button type="submit" class="tab-button">Add shift</button>\n  </form>\n  {{#each shifts}}\n  <div class="content-item" style="margin-bottom:4px;">\n    <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">\n      <strong>#{{id}}</strong>\n      <span>{{starts_at}} \u2192 {{ends_at}}</span>\n      <span class="content-item-meta">{{#if role}}{{role}}{{/if}}{{#if label}} \xb7 {{label}}{{/if}}{{#if note}} \xb7 {{note}}{{/if}}</span>\n      <button type="button" class="tab-button" style="font-size:0.72rem;"\n        data-method="DELETE" data-post="/schedule/shifts/{{id}}"\n        data-confirm="Delete shift #{{id}}?">delete</button>\n    </div>\n  </div>\n  {{else}}<div class="content-item-meta">No shifts in range.</div>{{/each}}\n</div>\n','<div class="catalog-list">\n{{#each items}}\n<div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.18);">\n  <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;">\n    <strong style="font-size:0.9rem;">{{name}}</strong>\n    <span style="font-size:0.85rem;opacity:0.85;">{{price_cents}} &#162; {{currency}}</span>\n  </div>\n  <div style="font-size:0.75rem;opacity:0.65;margin:2px 0;">\n    {{sku}}{{#if stock}} &middot; stock {{stock}}{{/if}}{{#if compare_at_cents}} &middot; was {{compare_at_cents}} &#162;{{/if}}{{#if active}} &middot; live{{else}} &middot; hidden{{/if}}\n  </div>\n  <div style="font-size:0.78rem;opacity:0.8;">{{description}}</div>\n</div>\n{{else}}<p style="opacity:0.7;font-size:0.85rem;">No catalog items yet.</p>{{/each}}\n\n<h3 style="margin:22px 0 8px;font-size:0.85rem;">Add / update product</h3>\n<form data-form style="display:grid;gap:8px;max-width:520px;">\n  <label>SKU <input name="sku" required placeholder="OP1-FIELD" /></label>\n  <label>Name <input name="name" required /></label>\n  <label>Description <input name="description" /></label>\n  <div style="display:flex;gap:8px;">\n    <label style="flex:1;">Price (&#162;) <input name="price_cents" type="number" min="0" value="0" /></label>\n    <label style="flex:1;">Stock <input name="stock" type="number" min="0" /></label>\n  </div>\n  <label><input type="checkbox" name="active" checked /> Active</label>\n  <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/admin/store/catalog">Save product</button>\n</form>\n</div>\n','<div class="driver-ledger">\n<h4 style="margin:0 0 8px;">Driver Shifts</h4>\n{{#each shifts.shifts}}\n<div style="display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>{{label}}</strong> \xb7 {{role}}</span><span>{{starts_at}} \u2192 {{ends_at}}{{#if note}} \xb7 {{note}}{{/if}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No shifts scheduled.</p>{{/each}}\n<h4 style="margin:16px 0 8px;">Ledger Entries</h4>\n{{#each entries.entries}}\n<div style="display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span>{{memo}} <em>({{ref_type}})</em></span><span>{{posted_at}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No entries posted.</p>{{/each}}\n</div>\n','<svg viewBox="0 0 100 64" style="width:100%;height:auto;display:block;background:#0d1117;border-radius:8px;">\n<text x="2" y="1.8" fill="#7dd3fc" font-size="2.6" font-family="sans-serif" font-weight="bold">COLD STORAGE</text>\n<text x="2" y="27.5" fill="#86efac" font-size="2.6" font-family="sans-serif" font-weight="bold">STORAGE UNITS</text>\n<text x="2" y="45.5" fill="#fbbf24" font-size="2.6" font-family="sans-serif" font-weight="bold">RV YARD</text>\n<rect x="48" y="15" width="24" height="10" rx="1.5" fill="#1e293b" stroke="#475569" stroke-width="0.4"/>\n<text x="50" y="20.5" fill="#94a3b8" font-size="2.4" font-family="sans-serif">Office / Lobby</text>\n{#each features}\n{#ifeq properties.name FZ-2 Walk-in Bay}<g>\n<rect x="2" y="3" width="44" height="22" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="3.0" y="6.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="3.0" y="9.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"cold-bay","qty":1}\' style="cursor:pointer;">\n<rect x="3.0" y="21.0" width="42" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="24.0" y="23.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="24.0" y="17.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name FZ-1 Meat Locker}<g>\n<rect x="48" y="3" width="24" height="10" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="49.0" y="6.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="49.0" y="9.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"cold-quarter","qty":1}\' style="cursor:pointer;">\n<rect x="49.0" y="9.0" width="22" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="60.0" y="11.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="60.0" y="11.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name U-101 5x5}<g>\n<rect x="2" y="29" width="18" height="14" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="3.0" y="32.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="3.0" y="35.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"unit-5x5","qty":1}\' style="cursor:pointer;">\n<rect x="3.0" y="39.0" width="16" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="11.0" y="41.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="11.0" y="39.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name U-102 10x10}<g>\n<rect x="22" y="29" width="18" height="14" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="23.0" y="32.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="23.0" y="35.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"unit-10x10","qty":1}\' style="cursor:pointer;">\n<rect x="23.0" y="39.0" width="16" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="31.0" y="41.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="31.0" y="39.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name U-103 10x20}<g>\n<rect x="42" y="29" width="26" height="14" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="43.0" y="32.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="43.0" y="35.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"unit-10x20","qty":1}\' style="cursor:pointer;">\n<rect x="43.0" y="39.0" width="24" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="55.0" y="41.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="55.0" y="39.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name RV-1 Spot A}<g>\n<rect x="2" y="47" width="46" height="15" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="3.0" y="50.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="3.0" y="53.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"rv-spot","qty":1}\' style="cursor:pointer;">\n<rect x="3.0" y="58.0" width="44" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="25.0" y="60.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="25.0" y="57.5" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}{#ifeq properties.name RV-2 Spot B}<g>\n<rect x="50" y="47" width="46" height="15" rx="1.5" stroke="#94a3b8" stroke-width="0.4"\n  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>\n<text x="51.0" y="50.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} \xb7 {{properties.size}}</text>\n<text x="51.0" y="53.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}\xa2/mo</text>\n{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body=\'{"sku":"rv-spot","qty":1}\' style="cursor:pointer;">\n<rect x="51.0" y="58.0" width="44" height="3.4" rx="0.8" fill="#16a34a"/>\n<text x="73.0" y="60.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}\n{{#ifeq properties.status occupied}}<text x="73.0" y="57.5" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}\n</g>{{/ifeq}}\n{else}<text x="4" y="10" fill="#94a3b8" font-size="3" font-family="sans-serif">No units published yet.</text>{/each}\n<text x="2" y="62.5" fill="#64748b" font-size="2.2" font-family="sans-serif">Green = available \xb7 Gray = occupied \xb7 Amber = cold/RV \xb7 Click ADD TO CART on an available unit</text>\n</svg>\n<p style="font-size:0.85rem;margin:10px 0 0;">Units are monthly rentals \u2014 added to your cart, then checkout at <a href="/cart">/cart</a>. Sign-in required to rent.</p>\n','<div class="folio-view">\n<h4 style="margin:0 0 8px;">My Folio \u2014 Orders &amp; Charges</h4>\n{{#each orders}}\n<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>#{{order_number}}</strong> \xb7 {{created_at}}</span>\n  <span>{{status}} \xb7 {{total_cents}}\xa2</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No charges on your folio.</p>{{/each}}\n</div>\n','<div class="gate-log">\n<h4 style="margin:0 0 8px;">Orders &amp; Gate Events</h4>\n{{#each orders}}\n<div data-form style="display:flex;justify-content:space-between;align-items:center;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>#{{order_number}}</strong> \xb7 {{guest_email}} \xb7 {{created_at}}</span>\n  <span>{{status}} \xb7 {{total_cents}}\xa2\n    {{#ifeq status pending}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-post="/admin/store/orders/{{id}}/status" data-body=\'{"status":"paid"}\'>Mark paid</button>{{/ifeq}}\n  </span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No orders yet.</p>{{/each}}\n</div>\n','<div class="grant-board">\n<h4 style="margin:0 0 8px;">Grant Drawdown Instances</h4>\n{{#each instances}}\n<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>{{subject_type}} #{{subject_id}}</strong> \xb7 {{current_stage}}</span>\n  <span>{{status}} \xb7 {{updated_at}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No drawdowns.</p>{{/each}}\n</div>\n','<div class="housekeeping">\n<h4 style="margin:0 0 8px;">Cabin Turnover</h4>\n{{#each features}}\n<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>{{properties.name}}</strong> \xb7 {{properties.bed_config}}</span>\n  <span>{{#ifeq properties.housekeeping_state dirty}}<span style="color:#e05555;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state cleaning}}<span style="color:#e0a030;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state inspected}}<span style="color:#4a9eff;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state ready}}<span style="color:#4af626;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state}}<span>{{properties.housekeeping_state}}</span>{{/ifeq}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No cabins.</p>{{/each}}\n</div>\n','<div class="ledger-view">\n<h4 style="margin:0 0 8px;">Trial Balance</h4>\n{{#each tb.accounts}}\n<div style="display:flex;justify-content:space-between;padding:5px 0;border-bottom:1px solid rgba(128,128,128,0.1);font-size:0.8rem;">\n  <span><strong>{{code}}</strong> {{name}} <em>({{type}})</em></span>\n  <span>{{balance_cents}}\xa2</span>\n</div>\n{{/each}}\n<p style="font-size:0.78rem;opacity:0.7;margin:6px 0 14px;">Debits {{tb.total_debits_cents}}\xa2 \xb7 Credits {{tb.total_credits_cents}}\xa2 \xb7 {{#ifeq tb.balanced true}}<span style="color:#4af626;">BALANCED</span>{{/ifeq}}{{#ifeq tb.balanced false}}<span style="color:#e05555;">OUT OF BALANCE</span>{{/ifeq}}</p>\n<h4 style="margin:0 0 8px;">Recent Entries</h4>\n{{#each entries.entries}}\n<div style="display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.8rem;">\n  <span>#{{id}} {{memo}} <em>({{ref_type}})</em></span><span>{{posted_at}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No entries.</p>{{/each}}\n</div>\n','<div class="odontogram">\n<div style="margin-bottom:10px;">\n  <label style="font-size:0.75rem;opacity:0.7;">Patient chart: </label>\n  <select data-set="chart" data-refresh style="padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">\n    <option value="">Select patient\u2026</option>\n    {{#each charts.items}}<option value="{{id}}">{{label}}</option>{{/each}}\n  </select>\n</div>\n{{#if chart.item}}\n<div style="border:2px solid #334155;border-radius:8px;padding:10px;background:#111827;">\n  <div style="display:flex;justify-content:space-between;gap:8px;">\n    <div style="display:flex;flex-direction:column;gap:3px;">\n      <div style="display:flex;gap:3px;"><div data-var="tooth=18" title="Tooth 18" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 18}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.18}}<span>{{chart.fields.odontogram.18}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=17" title="Tooth 17" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 17}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.17}}<span>{{chart.fields.odontogram.17}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=16" title="Tooth 16" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 16}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.16}}<span>{{chart.fields.odontogram.16}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=15" title="Tooth 15" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 15}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.15}}<span>{{chart.fields.odontogram.15}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=14" title="Tooth 14" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 14}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.14}}<span>{{chart.fields.odontogram.14}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=13" title="Tooth 13" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 13}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.13}}<span>{{chart.fields.odontogram.13}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=12" title="Tooth 12" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 12}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.12}}<span>{{chart.fields.odontogram.12}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=11" title="Tooth 11" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 11}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.11}}<span>{{chart.fields.odontogram.11}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div></div>\n      <div style="display:flex;gap:3px;"><div data-var="tooth=48" title="Tooth 48" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 48}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.48}}<span>{{chart.fields.odontogram.48}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=47" title="Tooth 47" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 47}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.47}}<span>{{chart.fields.odontogram.47}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=46" title="Tooth 46" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 46}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.46}}<span>{{chart.fields.odontogram.46}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=45" title="Tooth 45" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 45}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.45}}<span>{{chart.fields.odontogram.45}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=44" title="Tooth 44" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 44}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.44}}<span>{{chart.fields.odontogram.44}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=43" title="Tooth 43" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 43}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.43}}<span>{{chart.fields.odontogram.43}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=42" title="Tooth 42" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 42}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.42}}<span>{{chart.fields.odontogram.42}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=41" title="Tooth 41" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 41}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.41}}<span>{{chart.fields.odontogram.41}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div></div>\n    </div>\n    <div style="display:flex;flex-direction:column;gap:3px;">\n      <div style="display:flex;gap:3px;"><div data-var="tooth=21" title="Tooth 21" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 21}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.21}}<span>{{chart.fields.odontogram.21}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=22" title="Tooth 22" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 22}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.22}}<span>{{chart.fields.odontogram.22}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=23" title="Tooth 23" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 23}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.23}}<span>{{chart.fields.odontogram.23}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=24" title="Tooth 24" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 24}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.24}}<span>{{chart.fields.odontogram.24}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=25" title="Tooth 25" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 25}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.25}}<span>{{chart.fields.odontogram.25}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=26" title="Tooth 26" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 26}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.26}}<span>{{chart.fields.odontogram.26}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=27" title="Tooth 27" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 27}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.27}}<span>{{chart.fields.odontogram.27}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=28" title="Tooth 28" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 28}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.28}}<span>{{chart.fields.odontogram.28}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div></div>\n      <div style="display:flex;gap:3px;"><div data-var="tooth=31" title="Tooth 31" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 31}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.31}}<span>{{chart.fields.odontogram.31}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=32" title="Tooth 32" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 32}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.32}}<span>{{chart.fields.odontogram.32}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=33" title="Tooth 33" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 33}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.33}}<span>{{chart.fields.odontogram.33}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=34" title="Tooth 34" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 34}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.34}}<span>{{chart.fields.odontogram.34}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=35" title="Tooth 35" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 35}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.35}}<span>{{chart.fields.odontogram.35}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=36" title="Tooth 36" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 36}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.36}}<span>{{chart.fields.odontogram.36}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=37" title="Tooth 37" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 37}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.37}}<span>{{chart.fields.odontogram.37}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div><div data-var="tooth=38" title="Tooth 38" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 38}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.38}}<span>{{chart.fields.odontogram.38}}</span>{{else}}<span style="opacity:0.3">\xb7</span>{{/if}}</div></div>\n    </div>\n  </div>\n  <div style="display:flex;justify-content:space-between;font-size:0.6rem;opacity:0.5;margin-top:4px;"><span>RIGHT</span><span>LEFT</span></div>\n</div>\n{{#if tooth}}\n<div style="margin-top:10px;padding:8px;border:1px solid #334155;border-radius:6px;">\n  <div style="font-size:0.75rem;margin-bottom:6px;">Tooth <strong>{{tooth}}</strong> \u2014 set condition:</div>\n  <div style="display:flex;gap:6px;flex-wrap:wrap;">\n    <button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":"MOD"}}}\'>Filling</button><button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":"AMALGAM"}}}\'>Amalgam</button><button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":"CROWN"}}}\'>Crown</button><button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":"SEAL"}}}\'>Sealant</button><button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":"MISS"}}}\'>Missing</button><button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body=\'{"fields_merge":{"odontogram":{"{{tooth}}":null}}}\'>Clear</button>\n  </div>\n</div>\n{{/if}}\n<p style="font-size:0.72rem;opacity:0.6;margin-top:8px;">Chart fields are vault-encrypted; odontogram is a restricted field.</p>\n{{else}}\n<p style="opacity:0.6;font-size:0.85rem;">Select a patient chart to open the odontogram.</p>\n{{/if}}\n</div>\n','<div>\n  <details style="margin-bottom:12px;">\n    <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ Upload asset</summary>\n    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n      <input type="file" name="file" data-file="file" style="width:100%;margin-bottom:6px;">\n      <input type="text" name="title" placeholder="Title" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="text" name="tags" placeholder="Tags (comma separated)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="text" name="description" placeholder="Description (optional)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <button type="button" class="trellis-btn trellis-btn-sm" data-upload="/library/upload">Upload</button>\n    </div>\n  </details>\n\n  {{#each assets.assets}}\n  <div style="display:flex;align-items:center;gap:10px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">\n    <div style="flex-shrink:0;width:40px;height:40px;border-radius:6px;background:rgba(128,128,128,0.12);display:flex;align-items:center;justify-content:center;font-size:0.65rem;text-transform:uppercase;">\n      {{#ifeq kind image}}img{{else}}{{kind}}{{/ifeq}}\n    </div>\n    <div style="flex:1;min-width:0;">\n      <div style="font-size:0.85rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.72rem;opacity:0.65;">\n        {{filename}} \xb7 {{kind}}{{#each tags}} \xb7 {{this}}{{/each}}\n      </div>\n    </div>\n    <a class="trellis-btn trellis-btn-sm" href="{{path}}" target="_blank" rel="noopener" style="text-decoration:none;">Open</a>\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-method="DELETE" data-confirm="Delete this asset? The file stays on disk." data-post="/content/library/{{slug}}">Delete</button>\n  </div>\n  {{else}}\n  <p style="opacity:0.6;">No assets yet \u2014 upload the scattered images, articles and documents here.</p>\n  {{/each}}\n</div>\n','<div>\n  <details style="margin-bottom:12px;">\n    <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ Add release date</summary>\n    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n      <input type="text" name="title" placeholder="Title (e.g. Issue 12, Special edition)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="date" name="date" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="text" name="edition" placeholder="Edition label (optional, e.g. colour)" style="width:100%;margin-bottom:8px;box-sizing:border-box;">\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/content/releases">Add release</button>\n    </div>\n  </details>\n\n  {{#each items.items}}\n  <div data-form style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);flex-wrap:wrap;">\n    <div style="flex:1;min-width:140px;">\n      <div style="font-size:0.85rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.72rem;opacity:0.65;">\n        {{date}}{{#if edition}} \xb7 {{edition}}{{/if}}{{#if status}} \xb7 {{status}}{{/if}}\n      </div>\n    </div>\n    <button type="button" class="trellis-btn trellis-btn-sm"\n      data-method="DELETE" data-confirm="Delete this release date?" data-post="/content/releases/{{slug}}">Delete</button>\n  </div>\n  {{else}}\n  <p style="opacity:0.6;">No release dates yet \u2014 the countdown shows \u201ccoming soon\u201d until you add the next issue.</p>\n  {{/each}}\n</div>\n','<div>\n  <details style="margin-bottom:14px;">\n    <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ New document</summary>\n    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n      <input type="text" name="title" placeholder="Title" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <select name="kind" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n        <option value="article">Article</option>\n        <option value="artwork">Artwork</option>\n        <option value="letter">Letter</option>\n        <option value="photo">Photo</option>\n        <option value="column">Column</option>\n        <option value="want_ad">Want ad</option>\n        <option value="crossword">Crossword</option>\n        <option value="doodle">Doodle</option>\n        <option value="retraction">Retraction</option>\n        <option value="other">Other</option>\n      </select>\n      <input type="text" name="assigned_to" placeholder="Assign to (name/email, optional)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="text" name="media" placeholder="Media URLs, comma-separated (artwork/photo/doodle)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <textarea name="body" placeholder="Draft text or caption\u2026" rows="5" style="width:100%;margin-bottom:8px;box-sizing:border-box;"></textarea>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/pencraft/docs">Create draft</button>\n    </div>\n  </details>\n\n  <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:10px;">\n    {{#each board.draft}}\n    <div style="padding:8px;border:1px solid rgba(128,128,128,0.2);border-radius:6px;">\n      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">\n        {{kind}}{{#if word_count}} \xb7 {{word_count}}w{{/if}}{{#if by_name}} \xb7 {{by_name}}{{/if}}{{#if assigned_to}} \u2192 {{assigned_to}}{{/if}}\n      </div>\n      <div style="display:flex;gap:4px;flex-wrap:wrap;">\n        <button type="button" class="trellis-btn trellis-btn-sm" data-post="/pencraft/docs/{{slug}}/submit">Submit</button>\n        <button type="button" class="trellis-btn trellis-btn-sm" data-method="DELETE" data-confirm="Delete this draft?" data-post="/pencraft/docs/{{slug}}">\u2715</button>\n      </div>\n    </div>\n    {{/each}}\n\n    {{#each board.in_review}}\n    <div style="padding:8px;border:1px solid rgba(200,160,40,0.45);border-radius:6px;">\n      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">\n        {{kind}}{{#if word_count}} \xb7 {{word_count}}w{{/if}}{{#if by_name}} \xb7 {{by_name}}{{/if}}\n      </div>\n      <div style="display:flex;gap:4px;flex-wrap:wrap;">\n        <button type="button" class="trellis-btn trellis-btn-sm" data-post="/pencraft/docs/{{slug}}/approve">Approve</button>\n        <button type="button" class="trellis-btn trellis-btn-sm" data-prompt="What needs to change?" data-prompt-field="note" data-post="/pencraft/docs/{{slug}}/request-changes">Changes</button>\n      </div>\n    </div>\n    {{/each}}\n\n    {{#each board.approved}}\n    <div style="padding:8px;border:1px solid rgba(60,160,80,0.45);border-radius:6px;">\n      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">\n        {{kind}}{{#if reviewed_by}} \xb7 \u2713 {{reviewed_by}}{{/if}}\n      </div>\n      <div style="display:flex;gap:4px;flex-wrap:wrap;">\n        <button type="button" class="trellis-btn trellis-btn-sm" data-post="/pencraft/docs/{{slug}}/publish">Publish</button>\n      </div>\n    </div>\n    {{/each}}\n\n    {{#each board.published}}\n    <div style="padding:8px;border:1px solid rgba(128,128,128,0.2);border-radius:6px;opacity:0.85;">\n      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>\n      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">\n        {{kind}}{{#if word_count}} \xb7 {{word_count}}w{{/if}}{{#if reviewed_by}} \xb7 \u2713 {{reviewed_by}}{{/if}}\n      </div>\n    </div>\n    {{/each}}\n  </div>\n  {{#if board.draft}}{{else}}{{#if board.in_review}}{{else}}{{#if board.approved}}{{else}}{{#if board.published}}{{else}}\n  <p style="opacity:0.6;">No documents yet \u2014 create the first draft above.</p>\n  {{/if}}{{/if}}{{/if}}{{/if}}\n\n  <h3 style="margin:18px 0 8px;font-size:0.9rem;">Issues</h3>\n  <details style="margin-bottom:10px;">\n    <summary class="trellis-btn trellis-btn-sm" style="display:inline-block;cursor:pointer;">+ New issue</summary>\n    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">\n      <input type="text" name="title" placeholder="Issue title (e.g. Issue 12)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="date" name="release_date" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <input type="text" name="edition" placeholder="Edition (e.g. colour, b&w)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">\n      <textarea name="notes" placeholder="Notes for the printer / layout" rows="2" style="width:100%;margin-bottom:8px;box-sizing:border-box;"></textarea>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-post="/pencraft/issues">Create issue</button>\n    </div>\n  </details>\n\n  {{#each issues.issues}}\n  <div data-form style="padding:10px;border:1px solid rgba(128,128,128,0.2);border-radius:8px;margin-bottom:10px;">\n    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;">\n      <strong style="font-size:0.85rem;">{{title}}</strong>\n      <span style="font-size:0.75rem;opacity:0.65;">\n        {{status}}{{#if release_date}} \xb7 {{release_date}}{{/if}}{{#if edition}} \xb7 {{edition}}{{/if}}\n      </span>\n    </div>\n    {{#if notes}}<div style="font-size:0.72rem;opacity:0.6;margin:3px 0;">{{notes}}</div>{{/if}}\n\n    <div style="font-size:0.72rem;opacity:0.6;margin:8px 0 4px;">\n      Contents \u2014 drag (or focus a row and Alt+&uarr;/&darr;) to set page order, then Save:\n    </div>\n    <div data-sortable data-sort-name="items" style="border:1px dashed rgba(128,128,128,0.3);border-radius:6px;min-height:34px;">\n      {{#each resolved}}\n      <div data-sort-item="{{slug}}" draggable="true" tabindex="0"\n        style="display:flex;align-items:center;gap:8px;padding:6px 8px;border-bottom:1px solid rgba(128,128,128,0.12);font-size:0.8rem;">\n        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">\n          {{title}} <span style="opacity:0.55;">\xb7 {{kind}} \xb7 {{status}}</span>\n        </span>\n        <button type="button" class="trellis-btn trellis-btn-sm"\n          data-method="DELETE" data-confirm="Remove from this issue?" data-post="/pencraft/issues/{{issue_slug}}/items/{{slug}}">\u2715</button>\n      </div>\n      {{else}}\n      <div style="padding:8px;font-size:0.75rem;opacity:0.55;">No documents yet \u2014 add approved or published pieces below.</div>\n      {{/each}}\n    </div>\n\n    <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-top:8px;">\n      <select data-change-post="/pencraft/issues/{{slug}}/items" data-change-field="doc"\n        style="flex:1;min-width:160px;padding:4px 6px;font-size:0.78rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n        <option value="">+ Add document\u2026</option>\n        {{#each available}}<option value="{{slug}}">{{title}} ({{kind}})</option>{{/each}}\n      </select>\n      <select name="status" style="padding:4px 6px;font-size:0.78rem;">\n        <option value="planning"{{#ifeq status planning}} selected{{/ifeq}}>planning</option>\n        <option value="assembling"{{#ifeq status assembling}} selected{{/ifeq}}>assembling</option>\n        <option value="locked"{{#ifeq status locked}} selected{{/ifeq}}>locked</option>\n        <option value="released"{{#ifeq status released}} selected{{/ifeq}}>released</option>\n      </select>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-collect data-method="PUT" data-post="/pencraft/issues/{{slug}}">Save</button>\n      <button type="button" class="trellis-btn trellis-btn-sm" data-method="DELETE" data-confirm="Delete this issue? Documents are kept." data-post="/pencraft/issues/{{slug}}">Delete</button>\n    </div>\n  </div>\n  {{else}}<p style="opacity:0.6;font-size:0.85rem;">No issues yet.</p>{{/each}}\n</div>\n','<div class="order-list">\n{{#each orders.orders}}\n<div data-form style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.18);">\n  <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;">\n    <strong style="font-size:0.9rem;">{{order_number}}</strong>\n    <span style="font-size:0.85rem;opacity:0.85;">{{total_cents}} &#162; {{currency}}</span>\n  </div>\n  <div style="font-size:0.75rem;opacity:0.65;margin:2px 0 6px;">\n    {{status}} &middot; {{created_at}}{{#if po_number}} &middot; PO {{po_number}}{{/if}}\n  </div>\n  <div style="display:flex;gap:6px;align-items:center;">\n    <select name="status" style="padding:4px 8px;font-size:0.8rem;">\n      <option value="pending"{{#ifeq status pending}} selected{{/ifeq}}>pending</option>\n      <option value="paid"{{#ifeq status paid}} selected{{/ifeq}}>paid</option>\n      <option value="fulfilled"{{#ifeq status fulfilled}} selected{{/ifeq}}>fulfilled</option>\n      <option value="refunded"{{#ifeq status refunded}} selected{{/ifeq}}>refunded</option>\n      <option value="cancelled"{{#ifeq status cancelled}} selected{{/ifeq}}>cancelled</option>\n    </select>\n    <button type="button" class="trellis-btn trellis-btn-sm" data-collect\n      data-method="PUT" data-post="/admin/store/orders/{{id}}/status">Save</button>\n  </div>\n</div>\n{{else}}<p style="opacity:0.7;font-size:0.85rem;">No orders yet.</p>{{/each}}\n</div>\n','<div class="recall-list">\n<h4 style="margin:0 0 8px;">Patient Workflow Instances</h4>\n{{#each instances}}\n<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">\n  <span><strong>{{subject_type}} #{{subject_id}}</strong> \xb7 {{current_stage}}</span>\n  <span>{{status}} \xb7 {{updated_at}}</span>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.82rem;">No instances.</p>{{/each}}\n</div>\n','<div class="store-cart">\n{{#each items}}\n<div data-form style="display:flex;justify-content:space-between;align-items:center;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.85rem;gap:8px;">\n  <span style="flex:1;"><strong>{{item.name}}</strong> \xb7 {{line_total_cents}}\xa2</span>\n  <input name="qty" type="number" min="0" value="{{qty}}" style="width:56px;padding:4px;border-radius:6px;border:1px solid rgba(128,128,128,0.3);background:transparent;color:inherit;">\n  <button type="button" class="trellis-btn trellis-btn-sm" data-method="PATCH" data-post="/store/cart/items/{{id}}" data-collect>Update</button>\n  <button type="button" class="trellis-btn trellis-btn-sm" data-method="DELETE" data-post="/store/cart/items/{{id}}">Remove</button>\n</div>\n{{else}}<p style="opacity:0.6;font-size:0.85rem;">Your cart is empty \u2014 pick a unit on the <a href="/units">floorplan</a>.</p>{{/each}}\n<p style="font-size:0.9rem;margin:10px 0;">Subtotal: <strong>{{subtotal_cents}}\xa2</strong></p>\n<form data-form="checkout" style="display:flex;flex-direction:column;gap:8px;max-width:340px;">\n  <input name="guest_email" type="email" placeholder="Email for receipt" style="padding:7px;border-radius:6px;border:1px solid rgba(128,128,128,0.3);background:transparent;color:inherit;">\n  <button type="button" class="trellis-btn" data-post="/store/checkout" data-collect data-confirm="Place this order?">Checkout</button>\n</form>\n</div>\n','<div class="nc-wrap" style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div class="nc-head" style="display:flex;align-items:center;gap:10px;padding:12px 16px 10px;border-bottom:1px solid var(--border,rgba(128,128,128,0.2));flex-wrap:wrap;">\n    <strong style="font-size:0.95rem;">Node Console</strong>\n    <select data-set="node" data-cycle data-refresh style="flex:1;min-width:180px;max-width:320px;padding:4px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;" title="Pick a node \u2014 ArrowUp/ArrowDown cycles">\n      <option value="">Select a node\u2026</option>\n      {{#each nodes.nodes}}\n        <option value="{{id}}">{{display_name}} \u2014 {{address}}</option>\n      {{else}}\n        <option value="" disabled>No remote-admin nodes online</option>\n      {{/each}}\n    </select>\n    <span style="font-size:0.75rem;opacity:0.6;">surrogate admin \xb7 signed proxy</span>\n  </div>\n\n  <div class="nc-tabs" style="display:flex;gap:4px;padding:8px 16px 0;flex-wrap:wrap;">\n    <button type="button" class="tab-button active" data-tab="overview">Overview</button>\n    <button type="button" class="tab-button" data-tab="traffic">Traffic</button>\n    <button type="button" class="tab-button" data-tab="village">Village</button>\n    <button type="button" class="tab-button" data-tab="users">Users</button>\n    <button type="button" class="tab-button" data-tab="messages">Messages</button>\n    <button type="button" class="tab-button" data-tab="comments">Comments</button>\n    <button type="button" class="tab-button" data-tab="subs">Subscribers</button>\n    <button type="button" class="tab-button" data-tab="reports">Reports</button>\n    <button type="button" class="tab-button" data-tab="diag">Diagnostics</button>\n  </div>\n\n  <div class="nc-body" style="flex:1;overflow-y:auto;padding:12px 16px;">\n\n    <div data-tab-pane="overview">\n      <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:10px;margin-bottom:14px;">\n        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">\n          <div style="font-size:1.4rem;font-weight:700;">{{overview.pageviews}}</div>\n          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Pageviews</div>\n        </div>\n        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">\n          <div style="font-size:1.4rem;font-weight:700;">{{overview.unique_sessions}}</div>\n          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Sessions</div>\n        </div>\n        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">\n          <div style="font-size:1.4rem;font-weight:700;">{{users.total}}</div>\n          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Users</div>\n        </div>\n        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">\n          <div style="font-size:1.4rem;font-weight:700;">{{reports.open_count}}</div>\n          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Open reports</div>\n        </div>\n      </div>\n      <h5 class="nc-sub" style="margin:0 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Top pages</h5>\n      {{#each overview.top_pages}}\n        <div style="display:flex;justify-content:space-between;padding:4px 0;border-bottom:1px solid rgba(128,128,128,0.12);font-size:0.82rem;">\n          <span>{{page_slug}}</span><span style="opacity:0.7;">{{views}}</span>\n        </div>\n      {{else}}<p style="opacity:0.6;">No analytics yet.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="traffic" style="display:none;">\n      {{#if summary.traffic}}\n      <h5 class="nc-sub" style="margin:0 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Traffic (24h)</h5>\n      <div class="village-stats" style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:10px;">\n        <span class="village-chip">requests: {{summary.traffic.requests}}</span>\n        <span class="village-chip">visitors: {{summary.traffic.visitors}}</span>\n        <span class="village-chip">bandwidth: {{summary.traffic.bandwidth}}</span>\n        <span class="village-chip">errors: {{summary.traffic.errors}}</span>\n      </div>\n      {{#each summary.traffic.pages}}\n      <div class="village-hint" style="margin-top:4px;">\u2022 {{label}} \u2014 {{count}}</div>\n      {{/each}}\n      {{else}}\n      <p style="opacity:0.6;">Traffic stats unavailable for this node.</p>\n      {{/if}}\n    </div>\n\n    <div data-tab-pane="village" style="display:none;">\n      {{#if summary.village}}\n      <h5 class="nc-sub" style="margin:0 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Village \u2014 {{summary.village.name}}</h5>\n      <div class="village-stats" style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:10px;">\n        <span class="village-chip">hosted: {{#if summary.village.hosted}}yes{{else}}no{{/if}}</span>\n        <span class="village-chip">members: {{summary.village.member_count}}</span>\n        {{#if summary.village.geo_label}}<span class="village-chip">geo: {{summary.village.geo_label}}</span>{{/if}}\n      </div>\n      {{#each summary.village.vitals}}\n      <div style="display:flex;align-items:center;gap:6px;margin-bottom:4px;">\n        <span style="width:52px;" class="village-hint">{{key}}</span>\n        <div style="flex:1;background:#3a3f44;border-radius:3px;height:8px;overflow:hidden;">\n          <div style="height:8px;border-radius:3px;width:{{pct}}%;background:{{color}};"></div>\n        </div>\n      </div>\n      {{/each}}\n\n      {{#if summary.village.members}}\n      <h5 class="nc-sub" style="margin:14px 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Village members ({{summary.village.members.length}})</h5>\n      {{#each summary.village.members}}\n      <div style="display:flex;gap:8px;align-items:center;padding:2px 0;">\n        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>\n        <select class="form-select" style="width:auto;" data-method="POST" data-change-field="role" data-change-post="/admin/remote/nodes/{{node}}/proxy/village/role/{{user_id}}">\n          {{#each role_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{value}}</option>{{/each}}\n        </select>\n      </div>\n      {{/each}}\n      {{/if}}\n\n      {{#if summary.village.petitions}}\n      <h5 class="nc-sub" style="margin:14px 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Pending petitions ({{summary.village.petitions.length}})</h5>\n      {{#each summary.village.petitions}}\n      <div style="display:flex;gap:6px;align-items:center;padding:2px 0;">\n        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>\n        <button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/petitions/{{id}}/approve">\u2713</button>\n        <button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/petitions/{{id}}/deny">\u2717</button>\n      </div>\n      {{/each}}\n      {{/if}}\n\n      <div style="margin-top:10px;display:flex;gap:6px;flex-wrap:wrap;">\n        {{#ifeq summary.village.hosted true}}{{else}}<button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/host" data-body=\'{"hosted":true}\'>Host village</button>{{/ifeq}}\n        {{#ifeq summary.village.hosted true}}<button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/host" data-body=\'{"hosted":false}\'>Unhost village</button>{{/ifeq}}\n        <button type="button" class="village-btn" data-prompt="Invite village member by email:" data-prompt-field="email" data-post="/admin/remote/nodes/{{node}}/proxy/village/invite">Invite</button>\n        <button type="button" class="village-btn" data-confirm="Reset the village geomap?" data-post="/admin/remote/nodes/{{node}}/proxy/village/reset" data-body=\'{"confirm":"reset-geomap"}\'>Reset geomap</button>\n        <button type="button" class="village-btn" data-confirm="Reseed the village world?" data-post="/admin/remote/nodes/{{node}}/proxy/village/reseed" data-body=\'{"confirm":"reseed-world"}\'>Reseed world</button>\n      </div>\n      {{else}}\n      <p style="opacity:0.6;">No village data on this node.</p>\n      {{/if}}\n    </div>\n\n    <div data-tab-pane="users" style="display:none;">\n      <div style="display:flex;gap:8px;margin-bottom:10px;align-items:center;">\n        <input data-set="uq" data-refresh placeholder="Search users\u2026" style="flex:1;max-width:280px;padding:5px 9px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n        <span style="font-size:0.78rem;opacity:0.65;">{{users.total}} user(s)</span>\n      </div>\n      {{#each users.data}}\n        <div class="nc-user" style="display:flex;align-items:center;gap:10px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);flex-wrap:wrap;">\n          <div style="flex:1;min-width:180px;">\n            <strong style="font-size:0.88rem;">{{name}}</strong>\n            <span style="opacity:0.65;font-size:0.8rem;"> \xb7 {{email}}</span>\n          </div>\n          <span style="font-size:0.75rem;opacity:0.6;">{{role}}</span>\n          <select data-method="PUT" data-change-post="/admin/remote/nodes/{{node}}/proxy/users/{{id}}/role" data-change-field="role" style="padding:3px 6px;font-size:0.75rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n            {{#each role_options}}<option value="{{value}}"{{#ifeq selected true}} selected{{/ifeq}}>{{value}}</option>{{/each}}\n          </select>\n        </div>\n      {{else}}<p style="opacity:0.6;">No users.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="messages" style="display:none;">\n      <select data-set="mstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n        <option value="new">New</option>\n        <option value="read">Read</option>\n        <option value="archived">Archived</option>\n        <option value="">All</option>\n      </select>\n      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">{{messages.total}} message(s)</p>\n      {{#each messages.data}}\n        <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n          <div style="display:flex;justify-content:space-between;gap:8px;">\n            <strong>{{name}} &lt;{{email}}&gt;</strong>\n            <span>{{subject}}</span>\n          </div>\n          <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>\n          <div style="display:flex;gap:6px;flex-wrap:wrap;">\n            {{#ifeq status new}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"read"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark read</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"archived"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}\n            {{#ifeq status read}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"new"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark new</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"archived"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}\n            {{#ifeq status archived}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"new"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark new</button>\n            <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"read"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark read</button>{{/ifeq}}\n          </div>\n        </div>\n      {{else}}<p style="opacity:0.6;">No messages.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="comments" style="display:none;">\n      <select data-set="cstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n        <option value="pending">Pending</option>\n        <option value="approved">Approved</option>\n        <option value="rejected">Rejected</option>\n        <option value="spam">Spam</option>\n        <option value="">All</option>\n      </select>\n      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">{{comments.total}} comment(s)</p>\n      {{#each comments.data}}\n        <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">\n          <div style="display:flex;justify-content:space-between;gap:8px;">\n            <strong>{{author_name}} on {{collection}}/{{slug}}</strong>\n            <span style="font-size:0.78rem;opacity:0.65;">{{date_label}}</span>\n          </div>\n          <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>\n          <div style="display:flex;gap:6px;flex-wrap:wrap;">\n            {{#ifeq status approved}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"approved"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}/status">Approve</button>{{/ifeq}}\n            {{#ifeq status rejected}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"rejected"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}/status">Reject</button>{{/ifeq}}\n            {{#ifeq status spam}}{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"spam"}\' data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}/status">Spam</button>{{/ifeq}}\n            <button type="button" class="trellis-btn trellis-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}" data-confirm="Delete this comment?">Delete</button>\n          </div>\n        </div>\n      {{else}}<p style="opacity:0.6;">No comments.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="subs" style="display:none;">\n      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">{{subs.subscribers.length}} subscriber(s)</p>\n      {{#each subs.subscribers}}\n        <div style="display:flex;justify-content:space-between;gap:8px;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.85rem;">\n          <span><strong>{{name}}</strong> <span style="opacity:0.65;">&lt;{{email}}&gt;</span></span>\n          <span style="opacity:0.6;font-size:0.78rem;">{{date_label}}{{#if source}} \xb7 {{source}}{{/if}}</span>\n        </div>\n      {{else}}<p style="opacity:0.6;">No subscribers yet.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="reports" style="display:none;">\n      <div style="display:flex;align-items:center;gap:8px;margin-bottom:10px;">\n        <strong style="font-size:0.85rem;">Social Reports</strong>\n        {{#if reports.open_count}}<span style="background:#c0392b;color:#fff;border-radius:999px;padding:1px 9px;font-size:0.72rem;font-weight:600;">{{reports.open_count}} open</span>{{/if}}\n        <select data-set="rall" data-refresh style="margin-left:auto;padding:4px 8px;font-size:0.78rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <option value="">Open only</option>\n          <option value="1">All reports</option>\n        </select>\n      </div>\n      {{#each reports.reports}}\n        <div class="nc-report" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:12px 14px;margin-bottom:10px;{{#if reviewed}}opacity:0.65;{{/if}}">\n          <div style="display:flex;align-items:flex-start;justify-content:space-between;gap:10px;">\n            <div style="min-width:0;">\n              <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">\n                {{#if reason}}<span style="font-size:0.72rem;font-weight:600;text-transform:uppercase;letter-spacing:0.04em;background:rgba(192,57,43,0.12);color:#d0604f;border-radius:5px;padding:2px 7px;">{{reason}}</span>{{/if}}\n                {{#if reviewed}}<span style="font-size:0.72rem;opacity:0.7;">reviewed</span>{{/if}}\n                {{#if post_deleted}}<span style="font-size:0.72rem;opacity:0.7;">post deleted</span>{{/if}}\n              </div>\n              <div style="margin-top:6px;font-size:0.8rem;opacity:0.85;">post by <strong>{{author_name}}</strong> \xb7 reported by {{reporter_name}} \xb7 {{date_label}}</div>\n            </div>\n            <div style="flex-shrink:0;">\n              {{#ifeq reviewed false}}<button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/remote/nodes/{{node}}/proxy/social/admin/reports/{{id}}/resolve" data-confirm="Mark this report as reviewed?">Resolve</button>{{else}}<button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/remote/nodes/{{node}}/proxy/social/admin/reports/{{id}}/reopen">Reopen</button>{{/ifeq}}\n            </div>\n          </div>\n          {{#if post_excerpt}}<p style="margin:8px 0 0;white-space:pre-wrap;line-height:1.45;opacity:0.9;">{{post_excerpt}}</p>{{/if}}\n        </div>\n      {{else}}<p style="opacity:0.6;">No open reports.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="diag" style="display:none;">\n      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">ran {{diag.ran_at}} \xb7 {{diag.node}}</p>\n      {{#each diag.checks}}\n        <div style="display:flex;gap:8px;align-items:baseline;padding:5px 0;border-bottom:1px solid rgba(128,128,128,0.12);font-size:0.82rem;">\n          <span style="font-weight:700;min-width:16px;">{{#ifeq status pass}}\u2713{{else}}\u2717{{/ifeq}}</span>\n          <span style="min-width:170px;"><strong>{{name}}</strong></span>\n          <span style="opacity:0.75;">{{detail}}</span>\n        </div>\n      {{else}}<p style="opacity:0.6;">No diagnostics.</p>{{/each}}\n    </div>\n\n  </div>\n</div>\n','<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">\n  <button type="button" class="tab-button active" data-tab="pending">Pending</button>\n  <button type="button" class="tab-button" data-tab="provisioned">Provisioned</button>\n  <button type="button" class="tab-button" data-tab="rejected">Rejected</button>\n  <button type="button" class="tab-button" data-tab="all">All</button>\n</div>\n\n<div data-tab-pane="pending">\n  {{#each pending.data}}\n  <div class="content-item" style="margin-bottom:10px;">\n    <div class="content-item-title">{{business_name}} \xb7 {{website_type}}</div>\n    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; \xb7 status: {{status}}</div>\n    {{#if requested_config}}\n    <div class="content-item-meta">\n      {{#each requested_config.pages}}<span class="wr-tag">{{this}}</span> {{/each}}\n      {{#each requested_config.features}}<span class="wr-tag">{{this}}</span> {{/each}}\n      {{#if requested_config.plan}}plan: {{requested_config.plan}}{{/if}}\n    </div>\n    {{/if}}\n    {{#if website.domain}}<div class="content-item-meta">Provisioned: {{website.domain}} ({{website.status}})</div>{{/if}}\n    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}\n    <div style="display:flex;gap:8px;margin-top:8px;">\n      <button type="button" class="btn-primary btn-small"\n        data-method="PUT" data-post="/admin/website-requests/{{id}}/approve"\n        data-prompt="Domain for the provisioned site:"\n        data-prompt-field="domain">\u2714 Approve</button>\n      <button type="button" class="btn-danger btn-small"\n        data-method="PUT" data-post="/admin/website-requests/{{id}}/reject"\n        data-prompt="Reason for rejection (optional):"\n        data-prompt-field="notes">\u2716 Reject</button>\n    </div>\n  </div>\n  {{else}}\n  <div class="content-item-meta">No pending requests.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="provisioned" style="display:none;">\n  {{#each provisioned.data}}\n  <div class="content-item" style="margin-bottom:10px;">\n    <div class="content-item-title">{{business_name}} \xb7 {{website_type}}</div>\n    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; \xb7 status: {{status}}</div>\n    {{#if website.domain}}<div class="content-item-meta">Provisioned: {{website.domain}} ({{website.status}})</div>{{/if}}\n    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}\n  </div>\n  {{else}}\n  <div class="content-item-meta">No provisioned requests.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="rejected" style="display:none;">\n  {{#each rejected.data}}\n  <div class="content-item" style="margin-bottom:10px;">\n    <div class="content-item-title">{{business_name}} \xb7 {{website_type}}</div>\n    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; \xb7 status: {{status}}</div>\n    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}\n  </div>\n  {{else}}\n  <div class="content-item-meta">No rejected requests.</div>\n  {{/each}}\n</div>\n\n<div data-tab-pane="all" style="display:none;">\n  {{#each all.data}}\n  <div class="content-item" style="margin-bottom:10px;">\n    <div class="content-item-title">{{business_name}} \xb7 {{website_type}}</div>\n    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; \xb7 status: {{status}}</div>\n    {{#if website.domain}}<div class="content-item-meta">Provisioned: {{website.domain}} ({{website.status}})</div>{{/if}}\n    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}\n  </div>\n  {{else}}\n  <div class="content-item-meta">No requests yet.</div>\n  {{/each}}\n</div>\n','<div class="ws-wrap" style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">\n  <div class="ws-tabs" style="display:flex;gap:4px;padding:12px 16px 0;flex-wrap:wrap;">\n    <button type="button" class="tab-button active" data-tab="sites">Websites</button>\n    <button type="button" class="tab-button" data-tab="plans">Plans</button>\n  </div>\n  <div class="ws-body" style="flex:1;overflow-y:auto;padding:12px 16px;">\n\n    <div data-tab-pane="sites">\n      <div style="display:flex;gap:8px;margin-bottom:12px;align-items:center;flex-wrap:wrap;">\n        <input data-set="wq" data-refresh placeholder="Search domain or title\u2026" style="flex:1;min-width:160px;max-width:260px;padding:5px 9px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n        <select data-set="wstatus" data-refresh style="padding:5px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <option value="">All statuses</option>\n          <option value="active">Active</option>\n          <option value="inactive">Inactive</option>\n          <option value="pending">Pending</option>\n        </select>\n        <span style="font-size:0.78rem;opacity:0.65;">{{sites.total}} site(s)</span>\n      </div>\n\n      <details class="ws-new" style="margin-bottom:14px;border:1px solid var(--border,rgba(128,128,128,0.25));border-radius:10px;padding:10px 14px;">\n        <summary style="cursor:pointer;font-weight:600;font-size:0.88rem;">+ New website</summary>\n        <form data-form style="display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:8px;margin-top:12px;">\n          <input name="domain" required placeholder="domain.com" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="title" required placeholder="Site title" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <select name="template" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n            {{#each templates.templates}}<option value="{{type}}">{{label}}</option>{{/each}}\n          </select>\n          <select name="user_schema" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n            <option value="single">Single user</option>\n            <option value="team">Team</option>\n            <option value="company">Company</option>\n          </select>\n          <select name="plan_id" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n            <option value="">No plan</option>\n            {{#each plans.plans}}<option value="{{id}}">{{name}} \u2014 {{price_cents}}\xa2</option>{{/each}}\n          </select>\n          <input name="description" placeholder="Description (optional)" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <div style="grid-column:1/-1;"><button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/websites" data-collect data-confirm="Create this website?">Create website</button></div>\n        </form>\n      </details>\n\n      {{#each sites.data}}\n        <div class="ws-site" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:12px 14px;margin-bottom:10px;">\n          <div style="display:flex;align-items:flex-start;justify-content:space-between;gap:10px;flex-wrap:wrap;">\n            <div style="min-width:0;">\n              <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">\n                <strong style="font-size:0.92rem;">{{title}}</strong>\n                <span style="font-size:0.75rem;font-family:monospace;opacity:0.7;">{{domain}}</span>\n                <span style="font-size:0.72rem;border-radius:999px;padding:1px 9px;{{#ifeq status active}}background:rgba(80,160,80,0.15);{{else}}background:rgba(160,120,40,0.15);{{/ifeq}}">{{status}}</span>\n              </div>\n              <div style="margin-top:4px;font-size:0.78rem;opacity:0.7;">\n                {{user_schema}} schema{{#if plan.name}} \xb7 plan: {{plan.name}}{{/if}}{{#if owner.name}} \xb7 owner: {{owner.name}}{{/if}} \xb7 {{config_path}}\n              </div>\n            </div>\n            <div style="display:flex;gap:6px;flex-shrink:0;flex-wrap:wrap;">\n              <button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/websites/{{id}}/export" data-confirm="Queue a site export?">Export</button>\n              {{#ifeq status active}}\n                <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"inactive"}\' data-post="/admin/websites/{{id}}" data-confirm="Deactivate this website?">Deactivate</button>\n              {{else}}\n                <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"status":"active"}\' data-post="/admin/websites/{{id}}">Activate</button>\n              {{/ifeq}}\n            </div>\n          </div>\n        </div>\n      {{else}}<p style="opacity:0.6;">No websites match.</p>{{/each}}\n    </div>\n\n    <div data-tab-pane="plans" style="display:none;">\n      <details class="ws-newplan" style="margin-bottom:14px;border:1px solid var(--border,rgba(128,128,128,0.25));border-radius:10px;padding:10px 14px;">\n        <summary style="cursor:pointer;font-weight:600;font-size:0.88rem;">+ New plan</summary>\n        <form data-form style="display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:8px;margin-top:12px;">\n          <input name="slug" required placeholder="slug" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="name" required placeholder="Plan name" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="price_cents" required type="number" min="0" placeholder="Price (cents)" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="limits[websites]" required type="number" min="0" placeholder="Max websites" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="limits[pages]" required type="number" min="0" placeholder="Max pages" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="limits[storage_mb]" required type="number" min="0" placeholder="Storage MB" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <input name="sort_order" type="number" min="0" placeholder="Sort order" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">\n          <div style="grid-column:1/-1;"><button type="button" class="trellis-btn trellis-btn-sm" data-post="/admin/plans" data-collect data-confirm="Create this plan?">Create plan</button></div>\n        </form>\n      </details>\n\n      {{#each plans.plans}}\n        <div class="ws-plan" style="display:flex;align-items:center;gap:10px;padding:9px 0;border-bottom:1px solid rgba(128,128,128,0.15);flex-wrap:wrap;">\n          <div style="flex:1;min-width:200px;">\n            <strong style="font-size:0.88rem;">{{name}}</strong>\n            <span style="font-size:0.75rem;font-family:monospace;opacity:0.65;margin-left:6px;">{{slug}}</span>\n          </div>\n          <span style="font-size:0.82rem;">{{price_cents}}\xa2</span>\n          <span style="font-size:0.72rem;border-radius:999px;padding:1px 9px;{{#ifeq is_active true}}background:rgba(80,160,80,0.15);{{else}}background:rgba(160,120,40,0.15);{{/ifeq}}">{{#ifeq is_active true}}active{{else}}inactive{{/ifeq}}</span>\n          <button type="button" class="trellis-btn trellis-btn-sm" data-method="PUT" data-body=\'{"is_active":{{#ifeq is_active true}}false{{else}}true{{/ifeq}}}\' data-post="/admin/plans/{{id}}">{{#ifeq is_active true}}Deactivate{{else}}Activate{{/ifeq}}</button>\n        </div>\n      {{else}}<p style="opacity:0.6;">No plans defined \u2014 the public wizard has nothing to sell.</p>{{/each}}\n    </div>\n\n  </div>\n</div>\n','<div class="network-stat">\n  <div class="network-stat-value">{{value}}</div>\n  <div class="network-stat-label">{{label}}</div>\n</div>\n','<div>\n  <label class="office-field">Title <input type="text" data-field="title"></label>\n  <label class="office-field">Kind\n    <select data-field="kind" data-doc-kind>\n      {{#each kinds}}\n      <option value="{{value}}">{{label}}</option>\n      {{/each}}\n    </select>\n  </label>\n  <label class="office-field">Tags <input type="text" data-field="tags"><span class="office-field-hint">Comma-separated \u2014 song, recipe, poem, series\u2026</span></label>\n  <label class="office-field">Assign to <input type="text" data-field="assigned_to"><span class="office-field-hint">Who should pick this up (optional)</span></label>\n  <div data-doc-body></div>\n</div>\n','<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}">\n  <div class="office-row-title">{{title}}</div>\n  <div class="office-row-meta">\n    <span class="office-row-dot" style="background:{{status_color}}"></span>\n    <span class="office-meta-kind">{{kind_label}}</span>\n    <span class="office-meta-sep">\xb7</span>\n    <span class="office-meta-status" style="color:{{status_color}}">{{status_label}}</span>\n  </div>\n  {{#if tags}}<div class="office-row-tags">{{tags}}</div>{{/if}}\n</button>\n','<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}{{#if pinned}} office-row-pin{{/if}}" data-action="note-open" data-slug="{{slug}}">\n  <div class="office-row-title office-row-title--ellipsis">{{pin}}{{label}}</div>\n  <div class="office-row-time">{{updated}}</div>\n</button>\n','<div class="office-line-row{{#if done}} office-line-row--done{{/if}}">\n  <input type="checkbox" data-action="task-toggle" data-slug="{{slug}}"{{#if done}} checked{{/if}}>\n  <span class="office-line-label{{#if done}} office-line-label--done{{/if}}">{{text}}</span>\n  {{#if due}}<span class="office-due{{#if due_overdue}} office-due--overdue{{else}}{{#if due_today}} office-due--today{{/if}}{{/if}}">{{due_label}}</span>{{/if}}\n  {{#if list}}<span class="office-chip">{{list}}</span>{{/if}}\n  <span class="office-row-actions"><button type="button" class="trellis-btn trellis-btn-sm office-btn-danger-ghost" data-action="task-del" data-slug="{{slug}}">\u2715</button></span>\n</div>\n','<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}">\n  <div class="office-row-title office-row-title--ellipsis">{{title}}</div>\n  <div class="office-row-sub">{{subtitle}}</div>\n</button>\n','<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}" data-action="{{action}}" data-slug="{{slug}}">\n  <div class="office-row-title office-row-title--ellipsis">{{title}}</div>\n  <div class="office-row-sub">{{subtitle}}</div>\n</button>\n','<div class="office-line-row office-line-row--boxed">\n  <span class="office-status-chip{{#ifeq status shipped}} office-status-chip--muted{{/ifeq}}">{{status}}</span>\n  <span class="office-order-label{{#ifeq status shipped}} office-order-label--shipped{{/ifeq}}">{{label}}</span>\n  {{#if packed_stamp}}<span class="office-stamp">packed by {{packed_by_name}}</span>{{/if}}\n  {{#if shipped_stamp}}<span class="office-stamp">shipped by {{shipped_by_name}}</span>{{/if}}\n  {{#each actions}}<button type="button" class="trellis-btn trellis-btn-sm office-action{{#if primary}} office-action--primary{{else}} office-action--ghost{{/if}}" data-order-action="{{to}}">{{label}}</button>{{/each}}\n  {{#if can_delete}}<button type="button" class="trellis-btn trellis-btn-sm office-icon-danger" data-order-del title="Remove order">\u2715</button>{{/if}}\n</div>\n','<div class="office-line-row office-line-row--boxed">\n  <span class="office-slot-when">{{when}}</span>\n  <span class="office-slot-counts">{{counts}}</span>\n  {{#each votes}}<button type="button" class="trellis-btn trellis-btn-sm office-action{{#if active}} office-action--active{{else}} office-action--ghost{{/if}}" data-slot-vote="{{value}}">{{label}}</button>{{/each}}\n  <button type="button" class="trellis-btn trellis-btn-sm office-action office-action--pick" data-slot-pick title="Schedule the meeting for this time">Pick</button>\n</div>\n','<div class="office-line-row office-line-row--flat">\n  <span class="office-ledger-date">{{date}}</span>\n  <span class="office-ledger-kind">{{kind_label}}</span>\n  {{#if flag}}<span class="office-ledger-flag">{{flag}}</span>{{/if}}\n  <span class="office-ledger-desc">{{desc}}</span>\n  {{#if note}}<span class="office-ledger-note">\xb7 {{note}}</span>{{/if}}\n  {{#if amount}}<span class="office-ledger-amount{{#if neg}} office-ledger-amount--neg{{/if}}">{{amount}}</span>{{/if}}\n  <span class="office-ledger-bal">bal {{balance}}</span>\n  <span class="office-ledger-by">{{created_by}}</span>\n  {{#if can_moderate}}<button type="button" class="trellis-btn trellis-btn-sm office-icon-ghost" data-ledger-edit data-slug="{{slug}}" title="Edit entry">\u270e</button>\n  <button type="button" class="trellis-btn trellis-btn-sm office-icon-danger" data-ledger-del data-slug="{{slug}}">\u2715</button>{{/if}}\n</div>\n','<div class="office-line-row office-line-row--flat">\n  <div class="office-sub-main">\n    <div class="office-sub-name{{#if lapsed}} office-sub-name--lapsed{{/if}}">{{name}}</div>\n    <div class="office-sub-meta">{{meta}}</div>\n  </div>\n  {{#if can_moderate}}<button type="button" class="trellis-btn trellis-btn-sm office-icon-ghost" data-sub-edit data-slug="{{slug}}" title="Edit subscriber">\u270e</button>\n  <button type="button" class="trellis-btn trellis-btn-sm office-icon-danger" data-sub-del data-slug="{{slug}}">\u2715</button>{{/if}}\n</div>\n','<button type="button" class="office-conv-row{{#if active}} office-conv-row-active{{/if}}">\n  <span class="office-conv-ava">{{{avatars}}}</span>\n  <span class="office-conv-body">\n    <span class="office-conv-top"><span class="office-conv-title">{{title}}</span><span class="office-conv-meta">{{#if time}}<span class="office-conv-time">{{time}}</span>{{/if}}{{#if unread}}<span class="office-conv-unread">{{unread}}</span>{{/if}}</span></span>\n    {{#if preview}}<span class="office-conv-preview">{{preview}}</span>{{/if}}\n  </span>\n</button>\n','<div class="office-form">\n  <h3 class="office-form-title">New meeting</h3>\n  <input type="text" class="office-form-input" data-field="title" placeholder="Meeting title (e.g. Weekly sync)">\n  <div class="office-form-label">Proposed times \u2014 members vote yes / maybe / no:</div>\n  <div class="office-form-slots" data-slot-rows></div>\n  <button type="button" class="trellis-btn trellis-btn-sm office-form-slot-add" data-add-slot>+ Add a time</button>\n  <div class="office-form-label">\u2014or schedule for an exact time (no poll):</div>\n  <input type="datetime-local" data-field="exact">\n  <p class="office-form-hint">If an exact time is set it wins; otherwise the meeting opens as a poll over the proposed times.</p>\n  <button type="button" class="trellis-btn office-btn-primary" data-submit>Create meeting</button>\n</div>\n','<div class="office-form-slot-row"><input type="datetime-local"><button type="button" class="trellis-btn trellis-btn-sm office-icon-danger" data-slot-rm>\u2715</button></div>\n','<div class="office-form">\n  <h3 class="office-form-title">New event</h3>\n  <input type="text" data-field="title" placeholder="Title (e.g. Winter benefit concert)">\n  <input type="date" data-field="date" placeholder="Date">\n  <div class="office-form-time-row">\n    <input type="time" data-field="start" placeholder="Start">\n    <input type="time" data-field="end" placeholder="End">\n  </div>\n  <select data-field="venue"></select>\n  <div data-venue-add></div>\n  <input type="text" data-field="location" placeholder="Location detail (room, address\u2026)">\n  <input type="number" data-field="expected" placeholder="Expected income ($ \u2014 fundraising events)">\n  <div class="office-form-label" style="margin:0.4rem 0 0.35rem;">Notes</div>\n  <div data-notes></div>\n  <button type="button" class="trellis-btn office-btn-primary office-form-submit" data-submit>Create event</button>\n</div>\n','<div class="office-form office-form--wide">\n  <h3 class="office-form-title">New shipment batch</h3>\n  <input type="text" class="office-form-input" data-field="title" placeholder="Title (e.g. Issue 12 mailing)">\n  <div class="office-form-label">Orders \u2014 one per line (name + address, or whatever identifies the package):</div>\n  <textarea class="office-form-orders" data-field="orders" placeholder="Jane D. \u2014 12 Pine St&#10;Bob R. \u2014 44 Oak Ave"></textarea>\n  <label class="office-form-check"><input type="checkbox" data-field="include-subs"> <span>Also enroll all active subscribers as orders</span></label>\n  <div class="office-form-label office-form-label--gap">Consumables used per package (packing auto-logs these to the ledger):</div>\n  <div class="office-form-slots" data-cons-rows></div>\n  <datalist id="ship-consumables" data-cons-datalist></datalist>\n  <button type="button" class="trellis-btn trellis-btn-sm office-form-add-gap" data-add-cons>+ Consumable</button>\n  <button type="button" class="trellis-btn office-btn-primary office-form-submit" data-submit>Create shipment</button>\n</div>\n','<div class="office-form-slot-row">\n  <input type="text" class="office-form-cons-item" data-cons-item placeholder="Item" list="ship-consumables">\n  <input type="number" step="any" min="0" class="office-form-cons-qty" data-cons-qty value="1">\n  <input type="text" class="office-form-cons-unit" data-cons-unit placeholder="unit" value="count">\n  <button type="button" class="trellis-btn trellis-btn-sm office-icon-danger" data-cons-rm>\u2715</button>\n</div>\n','<div>\n  <div class="office-form-title-sm" data-form-title>Add subscriber</div>\n  <div class="office-field"><div class="office-field-label">Name</div><input type="text" data-field="name" placeholder="Full name *"></div>\n  <div class="office-field"><div class="office-field-label">Email</div><input type="email" data-field="email" placeholder="Email (optional)"></div>\n  <div class="office-field"><div class="office-field-label">Address</div><input type="text" data-field="addr1" placeholder="Street address"></div>\n  <div class="office-field"><input type="text" data-field="addr2" placeholder="Apt / line 2"></div>\n  <div class="office-field"><div class="office-field-label">City / State / Zip</div>\n    <div class="office-form-addr-row">\n      <input type="text" data-field="city" placeholder="City" class="office-sub-city">\n      <input type="text" data-field="state" placeholder="ST" class="office-sub-state">\n      <input type="text" data-field="zip" placeholder="Zip" class="office-sub-zip">\n    </div>\n  </div>\n  <div class="office-field"><div class="office-field-label">Subscription</div><select data-field="status"></select></div>\n  <div class="office-field"><div class="office-field-label">Member since</div><input type="date" data-field="since"></div>\n  <div class="office-field"><div class="office-field-label office-field-label--row">Subscription term <span data-term-help></span></div><select data-field="term"></select></div>\n  <div class="office-field"><div class="office-field-label">Sub ends (blank = ongoing)</div><input type="date" data-field="expires"></div>\n  <div class="office-field office-field--last"><div class="office-field-label">Note</div><input type="text" data-field="note" placeholder="Note (optional)"></div>\n  <div class="office-form-actions" data-actions></div>\n</div>\n','<div class="office-form-fields">\n  <div class="office-form-title-sm" data-form-title>Record entry</div>\n  <select data-field="kind"></select>\n  <div data-money-wrap>\n    <input type="number" min="0" step="0.01" placeholder="Amount ($)" data-field="amount">\n    <input type="text" placeholder="Category (e.g. subscriptions, printing)" data-field="category">\n  </div>\n  <select data-field="flag" style="display:none"></select>\n  <select data-field="subscriber" style="display:none" title="Link this payment to a subscriber \u2014 updates their status"></select>\n  <div data-inv-wrap style="display:none">\n    <input type="text" placeholder="Item (e.g. Envelopes, Stamps)" data-field="item">\n    <div class="office-form-addr-row">\n      <input type="number" step="any" placeholder="Qty" data-field="qty" class="office-ledger-qty">\n      <input type="text" placeholder="Unit (count, sheet\u2026)" data-field="unit" class="office-ledger-unit">\n    </div>\n  </div>\n  <input type="text" placeholder="Note (optional)" data-field="note">\n  <input type="date" data-field="date">\n  <div class="office-form-actions office-form-actions--tight" data-actions></div>\n</div>\n','<div class="office-form">\n  <h3 class="office-form-title" data-form-title>New venue</h3>\n  <input type="text" data-field="name" placeholder="Name (e.g. The Rusty Nail)">\n  <input type="text" data-field="location" placeholder="Location / town">\n  <input type="text" data-field="address" placeholder="Street address">\n  <input type="text" data-field="contact_name" placeholder="Contact name">\n  <input type="email" data-field="contact_email" placeholder="Contact email">\n  <input type="text" data-field="contact_phone" placeholder="Contact phone">\n  <input type="number" data-field="capacity" placeholder="Capacity">\n  <div class="office-amen-row">\n    <label class="office-amen"><input type="checkbox" data-amen="has_bar"> Bar</label>\n    <label class="office-amen"><input type="checkbox" data-amen="has_kitchen"> Kitchen</label>\n    <label class="office-amen"><input type="checkbox" data-amen="has_stage"> Stage</label>\n    <label class="office-amen"><input type="checkbox" data-amen="has_pa"> PA / sound</label>\n  </div>\n  <input type="text" data-field="website" placeholder="Website">\n  <textarea rows="3" data-field="social_media" placeholder="One URL per line"></textarea>\n  <div class="office-img-row"><input type="text" data-field="floor_plan" placeholder="Floor plan image URL"><button type="button" class="trellis-btn trellis-btn-sm office-img-upload" data-upload-single="floor_plan">Upload</button></div>\n  <div class="office-img-row"><input type="text" data-field="cover_image" placeholder="Cover image URL"><button type="button" class="trellis-btn trellis-btn-sm office-img-upload" data-upload-single="cover_image">Upload</button></div>\n  <textarea rows="3" data-field="interior_images" placeholder="One image URL per line"></textarea>\n  <button type="button" class="trellis-btn trellis-btn-sm office-btn-ghost office-form-add-gap" data-upload-interiors>Upload images</button>\n  <input type="text" data-field="notes" placeholder="Notes">\n  <input type="text" data-field="setup_notes" placeholder="Load-in / setup notes">\n  <input type="text" data-field="accessibility_notes" placeholder="Accessibility notes">\n  <button type="button" class="trellis-btn office-btn-primary office-form-submit" data-submit>Create venue</button>\n</div>\n','<div class="office-form">\n  <h3 class="office-form-title">New project</h3>\n  <input type="text" data-field="title" placeholder="Title (e.g. Issue 12 coverage)">\n  <div class="office-form-time-row">\n    <input type="text" data-field="series" placeholder="Series (optional, e.g. Monthly issues)">\n    <input type="date" data-field="due">\n  </div>\n  <div class="office-form-label" style="margin:0.4rem 0 0.35rem;">Notes</div>\n  <div data-notes></div>\n  <button type="button" class="trellis-btn office-btn-primary office-form-submit" data-submit>Create project</button>\n</div>\n','<div class="office-chat-msg">\n  <div class="office-chat-meta">\n    <span class="office-chat-sender{{#if mine}} office-chat-sender--mine{{/if}}">{{sender}}</span>\n    <span class="office-chat-time">{{time}}</span>\n    <button type="button" class="trellis-btn trellis-btn-sm office-chat-act" data-msg-reply title="Reply">\u21a9</button>\n    <button type="button" class="trellis-btn trellis-btn-sm office-chat-act" data-msg-react title="React">\u263a</button>\n  </div>\n  {{#if reply_quote}}<div class="office-chat-quote">{{reply_quote}}</div>{{/if}}\n  <div data-msg-extra></div>\n  {{#if body}}<div class="office-chat-bubble{{#if mine}} office-chat-bubble--mine{{/if}}">{{body}}</div>{{/if}}\n  {{#if has_reactions}}<div class="office-chat-reactions">{{#each reactions}}<button type="button" class="office-chat-reaction{{#if mine_rx}} office-chat-reaction--mine{{/if}}" data-react-emoji="{{emoji}}" title="Toggle reaction">{{label}}</button>{{/each}}</div>{{/if}}\n</div>\n','<div class="office-assembly-row" data-sort-item="{{doc_slug}}">\n  <span class="office-assembly-index">{{index}}</span>\n  <span class="office-assembly-title">{{title}}</span>\n  <button type="button" class="trellis-btn trellis-btn-sm office-assembly-btn" data-asm-move="-1" title="Move up">\u2191</button>\n  <button type="button" class="trellis-btn trellis-btn-sm office-assembly-btn" data-asm-move="1" title="Move down">\u2193</button>\n  <button type="button" class="trellis-btn trellis-btn-sm office-assembly-btn office-assembly-btn--danger" data-asm-remove title="Remove from issue">\u2715</button>\n</div>\n','<div class="office-poll-card">\n  <div class="office-poll-question">{{question}}</div>\n  {{#each options}}<button type="button" class="trellis-btn trellis-btn-sm office-poll-opt{{#if voted}} office-poll-opt--voted{{/if}}" data-poll-opt="{{id}}">{{label}}  \xb7  {{votes}}</button>{{/each}}\n</div>\n','<div class="office-call-overlay">\n  <div class="office-call-card">\n    <h2 class="office-call-title">Video calls</h2>\n    <p class="office-call-sub">Small-group calls run peer-to-peer between board members \u2014 nothing is recorded or routed through the server.</p>\n    <div data-call-rooms></div>\n    <div class="office-call-bar">\n      <button type="button" class="trellis-btn office-btn-modal" data-call-new>Start a call</button>\n      <button type="button" class="trellis-btn office-btn-modal office-muted" data-call-close>Close</button>\n    </div>\n  </div>\n</div>\n','<div class="office-call-room-row">\n  <span class="office-call-room-name">{{label}}</span>\n  <button type="button" class="trellis-btn trellis-btn-sm office-btn-compact" data-call-join data-call-slug="{{slug}}">Join</button>\n</div>\n','<div class="social-post bulletin-post{{#if dimmed}} bulletin-status-{{status}}{{/if}}">\n  <div class="social-post-head">\n    <a class="social-user-chip" href="/social/profile?id={{author_id}}"><span class="social-avatar">{{author_initial}}</span><span class="social-user-chip-text"><span class="social-user-chip-name">{{author_name}}</span></span></a>\n    <span class="social-kind-badge">{{category_label}}</span>\n    {{#if status_badge}}<span class="social-kind-badge">{{status_label}}</span>{{/if}}\n    {{#if org_name}}<span class="social-degree">{{org_name}}</span>{{/if}}\n    {{#if origin}}<span class="social-degree">via {{origin}}</span>{{/if}}\n    {{#if location}}<span class="social-degree">{{location}}</span>{{/if}}\n    <span class="social-post-when">{{when}}</span>\n  </div>\n  <p class="social-post-body">{{body}}</p>\n  {{#if meta}}<p class="bulletin-meta">{{meta}}</p>{{/if}}\n  {{#if has_actions}}<div class="social-post-actions">\n    {{#if can_claim}}<button type="button" class="social-btn social-btn-small social-btn-primary" data-action="bulletin-claim" data-id="{{id}}">Claim</button>{{/if}}\n    {{#if can_edit}}<button type="button" class="social-btn social-btn-small" data-action="bulletin-edit" data-id="{{id}}">Edit</button>\n    <button type="button" class="social-btn social-btn-small social-btn-resolve" data-action="bulletin-resolve" data-id="{{id}}">Resolve</button>\n    <button type="button" class="social-btn social-btn-small" data-action="bulletin-pause" data-id="{{id}}">Pause</button>{{/if}}\n    {{#if can_moderate}}<button type="button" class="social-btn social-btn-small social-btn-danger" data-action="bulletin-remove" data-id="{{id}}">Remove</button>{{/if}}\n    {{#if can_report}}<button type="button" class="social-btn social-btn-small" data-action="bulletin-report" data-id="{{id}}">Report</button>{{/if}}\n  </div>{{/if}}\n</div>\n','<div class="domicile-gate" style="max-width:520px;margin:12vh auto;padding:0 1.5rem;text-align:center;font-family:system-ui,sans-serif;">\n  <h1 style="font-size:1.6rem;margin-bottom:0.5rem;">{{site_name}}</h1>\n  <p style="opacity:0.7;margin-bottom:1.5rem;">Member space \u2014 sign in to manage your account, notifications, and bookings.</p>\n  <button type="button" class="trellis-btn" data-domicile-signin>Sign in</button>\n</div>\n','<div class="domicile-wrap" style="max-width:960px;margin:0 auto;padding:2rem 1.5rem 4rem;font-family:system-ui,sans-serif;">\n  <header style="display:flex;align-items:center;justify-content:space-between;gap:1rem;flex-wrap:wrap;margin-bottom:1.5rem;">\n    <div><strong style="font-size:1.25rem;">Member space</strong><span style="opacity:0.6;font-size:0.9rem;"> {{site_name}}</span></div>\n    <nav style="display:flex;gap:1rem;font-size:0.9rem;flex-wrap:wrap;">\n      <a href="/" style="color:inherit;text-decoration:none;opacity:0.85;">Home</a>\n      {{#if village}}<a href="/village" style="color:inherit;text-decoration:none;opacity:0.85;">Village</a>{{/if}}\n      {{#if social}}<a href="/social" style="color:inherit;text-decoration:none;opacity:0.85;">Social</a>{{/if}}\n    </nav>\n  </header>\n  <p style="font-size:0.95rem;opacity:0.8;margin:0 0 0.5rem;">Signed in as {{user_name}}.</p>\n  <div class="domicile-apps" style="display:flex;gap:1.25rem;font-size:0.9rem;margin-bottom:2rem;flex-wrap:wrap;">\n    <span data-bind="apps" hidden></span><span data-domicile-apps-out></span>\n  </div>\n  <div data-domicile-views></div>\n  <div style="margin-top:2.5rem;text-align:center;">\n    <button type="button" class="trellis-btn" data-domicile-signout>Sign out</button>\n  </div>\n</div>\n','{{#each links}}<a class="domicile-app-link" href="{{href}}" style="color:inherit;text-decoration:none;border-bottom:1px solid rgba(128,128,128,0.4);padding-bottom:1px;">{{label}}</a>{{/each}}{{#if show_empty}}<span style="opacity:0.6;">No workspaces available.</span>{{/if}}\n'],t.w)
B.a5={}
B.bu=new A.af(B.a5,[],t.w)
B.z=new A.af(B.a5,[],A.a7("af<b,@>"))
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
B.bD={KeyA:0,KeyB:1,KeyC:2,KeyD:3,KeyE:4,KeyF:5,KeyG:6,KeyH:7,KeyI:8,KeyJ:9,KeyK:10,KeyL:11,KeyM:12,KeyN:13,KeyO:14,KeyP:15,KeyQ:16,KeyR:17,KeyS:18,KeyT:19,KeyU:20,KeyV:21,KeyW:22,KeyX:23,KeyY:24,KeyZ:25,Digit1:26,Digit2:27,Digit3:28,Digit4:29,Digit5:30,Digit6:31,Digit7:32,Digit8:33,Digit9:34,Digit0:35,Minus:36,Equal:37,BracketLeft:38,BracketRight:39,Backslash:40,Semicolon:41,Quote:42,Backquote:43,Comma:44,Period:45,Slash:46}
B.a3=new A.af(B.bD,["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z","1","2","3","4","5","6","7","8","9","0","-","=","[","]","\\",";","'","`",",",".","/"],t.w)
B.bF={overview:0,account:1,notifications:2,sessions:3,messages:4,appointments:5,orders:6,site:7,village:8}
B.bv=new A.af(B.bF,[A.xC(),A.x0(),A.xG(),A.xK(),A.xE(),A.xB(),A.xI(),A.xN(),A.xO()],A.a7("af<b,h(cL,pP?)>"))
B.bE={BU:0,DD:1,FX:2,TP:3,YD:4,ZR:5}
B.bw=new A.af(B.bE,["MM","DE","FR","TL","YE","CD"],t.w)
B.o=new A.bd(0,"iOs")
B.E=new A.bd(1,"android")
B.A=new A.bd(2,"linux")
B.F=new A.bd(3,"windows")
B.q=new A.bd(4,"macOs")
B.a6=new A.bd(5,"unknown")
B.a8=new A.be(0,"cancel")
B.G=new A.be(1,"add")
B.bI=new A.be(2,"remove")
B.r=new A.be(3,"hover")
B.bJ=new A.be(4,"down")
B.B=new A.be(5,"move")
B.a9=new A.be(6,"up")
B.H=new A.bz(0,"touch")
B.I=new A.bz(1,"mouse")
B.aa=new A.bz(2,"stylus")
B.bK=new A.bz(3,"invertedStylus")
B.J=new A.bz(4,"trackpad")
B.ab=new A.bz(5,"unknown")
B.K=new A.dN(0,"none")
B.bL=new A.dN(1,"scroll")
B.bM=new A.dN(3,"scale")
B.bN=new A.kD(85,"unknown")
B.ac=new A.dr([B.q,B.A,B.F],A.a7("dr<bd>"))
B.by={"canvaskit.js":0}
B.bO=new A.bW(B.by,1,t.M)
B.bH={click:0,keyup:1,keydown:2,mouseup:3,mousedown:4,pointerdown:5,pointerup:6}
B.bP=new A.bW(B.bH,7,t.M)
B.bz={click:0,touchstart:1,touchend:2,pointerdown:3,pointermove:4,pointerup:5}
B.bQ=new A.bW(B.bz,6,t.M)
B.bR=new A.aS(null)
B.bS=A.aM("b7")
B.bT=A.aM("eX")
B.bU=A.aM("jl")
B.bV=A.aM("jm")
B.bW=A.aM("jB")
B.bX=A.aM("jC")
B.bY=A.aM("jD")
B.bZ=A.aM("h")
B.c_=A.aM("n")
B.c0=A.aM("l1")
B.c1=A.aM("l2")
B.c2=A.aM("l3")
B.c3=A.aM("l4")
B.M=new A.la(!1)
B.c4=new A.dY(0,"undefined")
B.ad=new A.dY(1,"forward")
B.c5=new A.dY(2,"backward")
B.c6=new A.h1(0,"unfocused")
B.ae=new A.h1(1,"focused")})();(function staticFields(){$.mD=null
$.am=A.e4("canvasKit")
$.tM=A.e4("_instance")
$.tO=A.j(t.N,A.a7("G<yj>"))
$.pL=!1
$.r0=null
$.mC=null
$.ry=0
$.bK=A.c([],t.c)
$.eH=B.W
$.hH=null
$.oE=null
$.pU=!1
$.qX=null
$.qG=0
$.fP=null
$.Z=null
$.qd=null
$.rf=1
$.nc=null
$.lR=null
$.cn=A.c([],t.G)
$.q6=null
$.pJ=null
$.pI=null
$.rD=null
$.rs=null
$.rI=null
$.ni=null
$.ny=null
$.pd=null
$.m8=A.c([],A.a7("m<v<n>?>"))
$.d0=null
$.eI=null
$.eJ=null
$.p5=!1
$.x=B.h
$.qt=""
$.qu=null
$.r4=A.j(t.N,A.a7("G<bA>(b,z<b,b>)"))
$.qm=null
$.B=null
$.rr=A.j(t.m,t.N)
$.kV=A.j(t.N,A.a7("e2"))
$.qj=A.j(t.N,A.a7("O"))
$.uZ=function(){var s=t.N
return A.j(s,s)}()})();(function lazyInitializers(){var s=hunkHelpers.lazy,r=hunkHelpers.lazyFinal
s($,"zi","ts",()=>{var q=A.aK().b
q=q==null?null:A.b3(q,"fontFallbackBaseUrl")
return(q==null?"https://fonts.gstatic.com/s/":q)+"roboto/v32/KFOmCnqEu92Fr1Me4GZLCzYlKw.woff2"})
r($,"yh","aN",()=>{var q,p=A.b3(A.b3(A.oq(),"window"),"screen")
p=p==null?null:A.b3(p,"width")
if(p==null)p=0
q=A.b3(A.b3(A.oq(),"window"),"screen")
q=q==null?null:A.b3(q,"height")
A.uT(p,q==null?0:q)
return new A.ff()})
r($,"yd","pj",()=>A.uC(A.a9(["preventScroll",!0],t.N,t.y)))
r($,"zk","tu",()=>{var q=A.b3(A.b3(A.oq(),"window"),"trustedTypes")
q.toString
return A.w4(q,"createPolicy","flutter-engine",{createScriptURL:A.aJ(new A.nb())})})
r($,"yV","po",()=>8589934852)
r($,"yW","td",()=>8589934853)
r($,"yX","pp",()=>8589934848)
r($,"yY","te",()=>8589934849)
r($,"z1","pr",()=>8589934850)
r($,"z2","th",()=>8589934851)
r($,"z_","pq",()=>8589934854)
r($,"z0","tg",()=>8589934855)
r($,"z6","tl",()=>458978)
r($,"z7","tm",()=>458982)
r($,"zo","pw",()=>458976)
r($,"zp","px",()=>458980)
r($,"za","tn",()=>458977)
r($,"zb","to",()=>458981)
r($,"z8","ps",()=>458979)
r($,"z9","pt",()=>458983)
r($,"yU","tc",()=>A.c([$.ps(),$.pt()],t.t))
r($,"yZ","tf",()=>A.a9([$.po(),new A.n_(),$.td(),new A.n0(),$.pp(),new A.n1(),$.te(),new A.n2(),$.pr(),new A.n3(),$.th(),new A.n4(),$.pq(),new A.n5(),$.tg(),new A.n6()],t.S,A.a7("D(aZ)")))
r($,"zr","py",()=>new A.fA(A.j(t.N,A.a7("cj"))))
r($,"yi","ac",()=>A.u5())
r($,"yq","rU",()=>new A.kA())
r($,"yr","rV",()=>new A.f0())
r($,"ys","b5",()=>new A.lN(A.j(t.S,A.a7("cV"))))
r($,"zh","eQ",()=>{A.pb()
A.pb()
A.pb()
return new A.iu(new A.iE(),A.j(t.S,A.a7("cQ")))})
r($,"zu","pz",()=>{var q=new A.fo()
q.h8()
return q})
s($,"zt","aX",()=>A.u0(A.b3(A.b3(A.oq(),"window"),"console")))
s($,"yc","rS",()=>{var q=$.aN(),p=A.cN(!1,t.i)
p=new A.f8(q,q.gjQ(),p)
p.en()
return p})
r($,"yT","os",()=>new A.mX().$0())
r($,"y9","rP",()=>A.rC("_$dart_dartClosure"))
r($,"y8","eP",()=>A.rC("_$dart_dartClosure_dartJSInterop"))
r($,"zs","tv",()=>B.h.bo(new A.nF()))
r($,"zj","tt",()=>A.c([new J.fs()],A.a7("m<dQ>")))
r($,"yz","rX",()=>A.bm(A.l0({
toString:function(){return"$receiver$"}})))
r($,"yA","rY",()=>A.bm(A.l0({$method$:null,
toString:function(){return"$receiver$"}})))
r($,"yB","rZ",()=>A.bm(A.l0(null)))
r($,"yC","t_",()=>A.bm(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(q){return q.message}}()))
r($,"yF","t2",()=>A.bm(A.l0(void 0)))
r($,"yG","t3",()=>A.bm(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(q){return q.message}}()))
r($,"yE","t1",()=>A.bm(A.qq(null)))
r($,"yD","t0",()=>A.bm(function(){try{null.$method$}catch(q){return q.message}}()))
r($,"yI","t5",()=>A.bm(A.qq(void 0)))
r($,"yH","t4",()=>A.bm(function(){try{(void 0).$method$}catch(q){return q.message}}()))
r($,"ze","tr",()=>A.uW(254))
r($,"z3","ti",()=>97)
r($,"zc","tp",()=>65)
r($,"z4","tj",()=>122)
r($,"zd","tq",()=>90)
r($,"z5","tk",()=>48)
r($,"yK","pn",()=>A.v4())
r($,"yl","pk",()=>$.tv())
r($,"yR","tb",()=>A.uA(4096))
r($,"yP","t9",()=>new A.mq().$0())
r($,"yQ","ta",()=>new A.mp().$0())
r($,"yL","t6",()=>A.uy(A.r2(A.c([-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-1,-2,-2,-2,-2,-2,62,-2,62,-2,63,52,53,54,55,56,57,58,59,60,61,-2,-2,-2,-1,-2,-2,-2,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,-2,-2,-2,-2,63,-2,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,-2,-2,-2,-2,-2],t.t))))
r($,"yO","t8",()=>A.fR("^[\\-\\.0-9A-Z_a-z~]*$",!1))
r($,"ya","rQ",()=>A.fR("^([+-]?\\d{4,6})-?(\\d\\d)-?(\\d\\d)(?:[ T](\\d\\d)(?::?(\\d\\d)(?::?(\\d\\d)(?:[.,](\\d+))?)?)?( ?[zZ]| ?([-+])(\\d\\d)(?::?(\\d\\d))?)?)?$",!1))
r($,"yS","hP",()=>A.eN(B.c_))
r($,"yg","rT",()=>J.ty(B.bx.gaD(A.uz(A.r2(A.c([1],t.t)))),0,null).getInt8(0)===1?B.Q:B.am)
r($,"zm","pv",()=>new A.iC(A.j(t.N,A.a7("ce"))))
r($,"y6","rO",()=>new A.is())
s($,"zl","N",()=>$.rO())
r($,"zf","pu",()=>A.qo("bind"))
r($,"yb","rR",()=>new A.iT(A.j(t.N,A.a7("+at,met(O,D)"))))
r($,"ye","aC",()=>{var q=new A.fa(),p=A.tJ(q.ghP())
q.a!==$&&A.or()
q.a=p
return q})
r($,"yw","rW",()=>new A.kI(A.j(A.a7("qp"),t.z)))
r($,"zq","d8",()=>$.rW())
r($,"yn","pl",()=>new A.k3(A.c([],A.a7("m<dD>")),A.cN(!1,A.a7("dD"))))
r($,"yM","t7",()=>A.fR("\\{\\{(\\{)?(.*?)(\\})?\\}\\}",!0))
r($,"zg","d7",()=>A.qo("api"))
r($,"yy","pm",()=>A.cN(!1,t.N))})();(function nativeSupport(){!function(){var s=function(a){var m={}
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
hunkHelpers.setOrUpdateInterceptorsByTag({SharedArrayBuffer:A.cF,ArrayBuffer:A.cE,ArrayBufferView:A.dI,DataView:A.dG,Float32Array:A.fB,Float64Array:A.fC,Int16Array:A.fD,Int32Array:A.fE,Int8Array:A.fF,Uint16Array:A.dJ,Uint32Array:A.fG,Uint8ClampedArray:A.dK,CanvasPixelArray:A.dK,Uint8Array:A.bc})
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
var s=A.nA
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()