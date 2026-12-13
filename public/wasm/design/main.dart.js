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
if(a[b]!==s){A.zi(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.e(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.r_(b)
return new s(c,this)}:function(){if(s===null)s=A.r_(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.r_(a).prototype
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
r8(a,b,c,d){return{i:a,p:b,e:c,x:d}},
pO(a){var s,r,q,p,o,n=a[v.dispatchPropertyName]
if(n==null)if($.r4==null){A.z2()
n=a[v.dispatchPropertyName]}if(n!=null){s=n.p
if(!1===s)return n.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return n.i
if(n.e===r)throw A.b(A.tr("Return interceptor for "+A.a(s(a,n))))}q=a.constructor
if(q==null)p=null
else{o=$.og
if(o==null)o=$.og=v.getIsolateTag("_$dart_js")
p=q[o]}if(p!=null)return p
p=A.z7(a)
if(p!=null)return p
if(typeof a=="function")return B.aP
s=Object.getPrototypeOf(a)
if(s==null)return B.ad
if(s===Object.prototype)return B.ad
if(typeof q=="function"){o=$.og
if(o==null)o=$.og=v.getIsolateTag("_$dart_js")
Object.defineProperty(q,o,{value:B.O,enumerable:false,writable:true,configurable:true})
return B.O}return B.O},
rU(a,b){if(a<0||a>4294967295)throw A.b(A.ae(a,0,4294967295,"length",null))
return J.w4(new Array(a),b)},
rV(a,b){if(a<0)throw A.b(A.ax("Length must be a non-negative integer: "+a,null))
return A.e(new Array(a),b.i("u<0>"))},
w4(a,b){var s=A.e(a,b.i("u<0>"))
s.$flags=1
return s},
w5(a,b){return J.rv(a,b)},
rW(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
rX(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.rW(r))break;++b}return b},
rY(a,b){var s,r
for(;b>0;b=s){s=b-1
r=a.charCodeAt(s)
if(r!==32&&r!==13&&!J.rW(r))break}return b},
ct(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.cF.prototype
return J.dt.prototype}if(typeof a=="string")return J.bD.prototype
if(a==null)return J.ds.prototype
if(typeof a=="boolean")return J.fq.prototype
if(Array.isArray(a))return J.u.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ar.prototype
if(typeof a=="symbol")return J.c8.prototype
if(typeof a=="bigint")return J.c7.prototype
return a}if(a instanceof A.n)return a
return J.pO(a)},
ap(a){if(typeof a=="string")return J.bD.prototype
if(a==null)return a
if(Array.isArray(a))return J.u.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ar.prototype
if(typeof a=="symbol")return J.c8.prototype
if(typeof a=="bigint")return J.c7.prototype
return a}if(a instanceof A.n)return a
return J.pO(a)},
aJ(a){if(a==null)return a
if(Array.isArray(a))return J.u.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ar.prototype
if(typeof a=="symbol")return J.c8.prototype
if(typeof a=="bigint")return J.c7.prototype
return a}if(a instanceof A.n)return a
return J.pO(a)},
yV(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.cF.prototype
return J.dt.prototype}if(a==null)return a
if(!(a instanceof A.n))return J.bw.prototype
return a},
yW(a){if(typeof a=="number")return J.c6.prototype
if(a==null)return a
if(!(a instanceof A.n))return J.bw.prototype
return a},
yX(a){if(typeof a=="number")return J.c6.prototype
if(typeof a=="string")return J.bD.prototype
if(a==null)return a
if(!(a instanceof A.n))return J.bw.prototype
return a},
r3(a){if(typeof a=="string")return J.bD.prototype
if(a==null)return a
if(!(a instanceof A.n))return J.bw.prototype
return a},
pN(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.ar.prototype
if(typeof a=="symbol")return J.c8.prototype
if(typeof a=="bigint")return J.c7.prototype
return a}if(a instanceof A.n)return a
return J.pO(a)},
B(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.ct(a).S(a,b)},
b1(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.uv(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.ap(a).h(a,b)},
rr(a,b,c){if(typeof b==="number")if((Array.isArray(a)||A.uv(a,a[v.dispatchPropertyName]))&&!(a.$flags&2)&&b>>>0===b&&b<a.length)return a[b]=c
return J.aJ(a).j(a,b,c)},
rs(a){if(typeof a==="number")return Math.abs(a)
return J.yV(a).eL(a)},
cv(a,b){return J.aJ(a).A(a,b)},
rt(a,b){return J.aJ(a).P(a,b)},
ru(a){return J.pN(a).eP(a)},
vo(a,b,c){return J.pN(a).bT(a,b,c)},
qa(a){return J.pN(a).eR(a)},
vp(a,b,c){return J.pN(a).bU(a,b,c)},
rv(a,b){return J.yX(a).a7(a,b)},
vq(a,b){return J.ap(a).E(a,b)},
hO(a,b){return J.aJ(a).N(a,b)},
hP(a){return J.aJ(a).gY(a)},
aC(a){return J.ct(a).gD(a)},
rw(a){return J.ap(a).gC(a)},
rx(a){return J.ap(a).gK(a)},
T(a){return J.aJ(a).gu(a)},
W(a){return J.ap(a).gk(a)},
ry(a){return J.ct(a).gM(a)},
vr(a,b){return J.ap(a).bq(a,b)},
qb(a,b,c){return J.aJ(a).ac(a,b,c)},
rz(a,b,c){return J.aJ(a).b8(a,b,c)},
vs(a,b){return J.ap(a).sk(a,b)},
hQ(a,b){return J.aJ(a).aa(a,b)},
vt(a,b){return J.r3(a).h_(a,b)},
vu(a,b){return J.r3(a).ai(a,b)},
vv(a,b){return J.aJ(a).fB(a,b)},
a9(a){return J.yW(a).am(a)},
hR(a){return J.aJ(a).dn(a)},
b2(a){return J.ct(a).l(a)},
hS(a){return J.r3(a).an(a)},
al(a,b){return J.aJ(a).bx(a,b)},
J:function J(){},
fq:function fq(){},
ds:function ds(){},
du:function du(){},
bF:function bF(){},
fK:function fK(){},
bw:function bw(){},
ar:function ar(){},
c7:function c7(){},
c8:function c8(){},
u:function u(a){this.$ti=a},
fp:function fp(){},
lW:function lW(a){this.$ti=a},
cx:function cx(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
c6:function c6(){},
cF:function cF(){},
dt:function dt(){},
bD:function bD(){}},A={
u_(){var s=A.uo(1,1)
if(A.rK(s,"webgl2")!=null){if($.S().ga0()===B.o)return 1
return 2}if(A.rK(s,"webgl")!=null)return 1
return-1},
ul(){var s=v.G
return s.Intl.v8BreakIterator!=null&&s.Intl.Segmenter!=null},
wI(a){var s=null
if(!("RequiresClientICU" in a))return!1
return A.oZ(A.w6(a,"RequiresClientICU",s,s,s,s))},
yU(a){var s,r="chromium/canvaskit.js"
switch(a.a){case 0:s=A.e([],t.s)
if(A.ul())s.push(r)
s.push("canvaskit.js")
break
case 1:s=A.e(["canvaskit.js"],t.s)
break
case 2:s=A.e([r],t.s)
break
case 3:s=A.e(["experimental_webparagraph/canvaskit.js"],t.s)
break
default:s=null}return s},
xL(){var s=A.yU(A.aQ().geU())
return new A.a1(s,new A.p4(),A.ai(s).i("a1<1,c>"))},
yH(a,b){return b+a},
hI(){var s=0,r=A.r(t.m),q,p,o,n
var $async$hI=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:o=A
n=A
s=4
return A.k(A.pf(A.xL()),$async$hI)
case 4:s=3
return A.k(n.bV(b.default({locateFile:A.qU(A.xU())}),t.K),$async$hI)
case 3:p=o.aZ(b)
if(A.wI(p.ParagraphBuilder)&&!A.ul())throw A.b(A.ag("The CanvasKit variant you are using only works on Chromium browsers. Please use a different CanvasKit variant, or use a Chromium browser."))
q=p
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$hI,r)},
pf(a){var s=0,r=A.r(t.m),q,p=2,o=[],n,m,l,k,j,i
var $async$pf=A.t(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:m=a.$ti,l=new A.b6(a,a.gk(0),m.i("b6<ac.E>")),m=m.i("ac.E")
case 3:if(!l.m()){s=4
break}k=l.d
n=k==null?m.a(k):k
p=6
s=9
return A.k(A.pe(n),$async$pf)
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
case 4:throw A.b(A.ag("Failed to download any of the following CanvasKit URLs: "+a.l(0)))
case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$pf,r)},
pe(a){var s=0,r=A.r(t.m),q,p,o
var $async$pe=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:p=v.G
o=p.window.document.baseURI
p=o==null?new p.URL(a):new p.URL(a,o)
s=3
return A.k(A.bV(import(A.yP(p.toString())),t.m),$async$pe)
case 3:q=c
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$pe,r)},
wD(a,b,c){var s=new v.G.window.flutterCanvasKit.Font(c),r=A.mA(A.e([0],t.t))
s.getGlyphBounds(r,null,null)
return new A.cg(b,a,c)},
vz(){var s=A.aQ().b
s=s==null?null:s.canvasKitForceMultiSurfaceRasterizer
if((s==null?!1:s)||$.S().ga5()===B.q||$.S().ga5()===B.u)return new A.mv(new A.fF(new A.cd(A.y(t.m,t.L)),new A.il(),A.e([],t.cO)),A.y(t.U,t.dT))
return new A.mB(new A.fD(new A.cb(A.y(t.m,t.L)),new A.im(),A.e([],t.bl)),A.y(t.U,t.g5))},
wo(a,b){var s,r=t.eH,q=A.e([],r)
r=A.e([],r)
s=A.an(v.G.document,"flt-scene")
a.ga_().dz(s)
return new A.cc(new A.f4(q,r,t.bR),a,new A.fR(),new A.f_(),s)},
aQ(){var s,r=$.tZ
if(r==null){r=v.G.window.flutterConfiguration
s=new A.lF()
if(r!=null)s.b=r
$.tZ=s
r=s}return r},
mA(a){$.S()
return a},
wm(a){var s=A.a7(a)
s.toString
return s},
dh(a,b){var s=a.getComputedStyle(b)
return s},
vK(a){return new A.j5(a)},
z5(){var s,r,q=$.p1
if(q!=null)return q
try{q=v.G
s=q.window.parent
if(s==null){$.p1=!1
return!1}q=s!==q.window
$.p1=q
return q}catch(r){$.p1=!0
return!0}},
vM(a){var s=a.languages
if(s==null)s=null
else{s=B.b.ac(s,new A.j8(),t.N)
s=A.P(s,s.$ti.i("ac.E"))}return s},
an(a,b){var s=a.createElement(b)
return s},
at(a){return A.a0($.A.eT(a,t.H,t.m))},
vN(a){var s
while(a.firstChild!=null){s=a.firstChild
s.toString
a.removeChild(s)}},
z(a,b,c){a.setProperty(b,c,"")},
rK(a,b){var s=a.getContext(b)
return s},
uo(a,b){var s
$.uq=$.uq+1
s=A.an(v.G.window.document,"canvas")
if(b!=null)s.width=b
if(a!=null)s.height=a
return s},
zd(a){return A.bV(v.G.window.fetch(a),t.X).af(new A.q7(),t.m)},
hK(a){return A.z_(a)},
z_(a){var s=0,r=A.r(t.e),q,p=2,o=[],n,m,l,k
var $async$hK=A.t(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:p=4
s=7
return A.k(A.zd(a),$async$hK)
case 7:n=c
q=new A.fk(a,n)
s=1
break
p=2
s=6
break
case 4:p=3
k=o.pop()
m=A.N(k)
throw A.b(new A.lM(a,m))
s=6
break
case 3:s=2
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$hK,r)},
vO(a){return A.bV(a.arrayBuffer(),t.X).af(new A.j9(),t.A)},
wY(a){return A.bV(a.read(),t.X).af(new A.nZ(),t.m)},
vL(a){return A.bV(a.load(),t.X).af(new A.j6(),t.m)},
yN(a,b,c){var s,r,q=v.G
if(c==null)return new q.FontFace(a,A.mA(b))
else{q=q.FontFace
s=A.mA(b)
r=A.a7(c)
r.toString
return new q(a,s,r)}},
rL(a,b,c){a.addEventListener(b,c)
return new A.f6(b,a,c)},
up(a){return new v.G.ResizeObserver(A.qU(new A.pH(a)))},
yP(a){if(v.G.window.trustedTypes!=null)return $.vm().createScriptURL(a)
return a},
hJ(a){return A.yT(a)},
yT(a){var s=0,r=A.r(t.dY),q,p,o,n,m,l,k
var $async$hJ=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:m={}
k=t.e
s=3
return A.k(A.hK(a.cj("FontManifest.json")),$async$hJ)
case 3:l=k.a(c)
if(!l.gd8()){$.b0().$1("Font manifest does not exist at `"+l.a+"` - ignoring.")
q=new A.dn(A.e([],t.gb))
s=1
break}p=B.P.h2(B.a3)
m.a=null
o=p.ap(new A.hs(new A.pK(m),[],t.cm))
s=4
return A.k(l.gfl().c9(new A.pL(o)),$async$hJ)
case 4:o.B()
m=m.a
if(m==null)throw A.b(A.bX(u.T))
m=J.qb(t.j.a(m),new A.pM(),t.gd)
n=A.P(m,m.$ti.i("ac.E"))
q=new A.dn(n)
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$hJ,r)},
w0(a,b){return new A.dl()},
pU(a){var s=0,r=A.r(t.H),q,p,o
var $async$pU=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:if($.eF!==B.Z){s=1
break}$.eF=B.aH
p=A.aQ()
if(a!=null)p.b=a
if(!B.a.F("ext.flutter.disassemble","ext."))A.av(A.cw("ext.flutter.disassemble","method","Must begin with ext."))
if($.u2.h(0,"ext.flutter.disassemble")!=null)A.av(A.ax("Extension already registered: ext.flutter.disassemble",null))
$.u2.j(0,"ext.flutter.disassemble",$.A.jw(new A.pV(),t.aQ,t.N,t.ck))
p=A.aQ().b
o=new A.ib(p==null?null:p.assetBase)
A.yq(o)
s=3
return A.k(A.ql(A.e([new A.pW().$0(),A.hG()],t.fG),t.H),$async$pU)
case 3:$.eF=B.a_
case 1:return A.p(q,r)}})
return A.q($async$pU,r)},
r5(){var s=0,r=A.r(t.H),q,p,o,n,m
var $async$r5=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:if($.eF!==B.a_){s=1
break}$.eF=B.aI
p=$.S().ga0()
if($.fP==null)$.fP=A.wC(p===B.r)
if($.qo==null)$.qo=A.w7()
p=v.G
if(p.document.querySelector("meta[name=generator][content=Flutter]")==null){o=A.an(p.document,"meta")
o.name="generator"
o.content="Flutter"
p.document.head.append(o)}p=A.aQ().b
p=p==null?null:p.multiViewEnabled
if(!(p==null?!1:p)){p=A.aQ().b
p=p==null?null:p.hostElement
if($.pC==null){n=$.ak()
m=new A.cD(A.qk(null,t.H),0,n,A.rM(p),A.rJ(p))
m.dE(0,n,p,null)
$.pC=m
p=n.ga1()
n=$.pC
n.toString
p.kL(n)}$.pC.toString}$.eF=B.aJ
case 1:return A.p(q,r)}})
return A.q($async$r5,r)},
yq(a){if(a===$.hF)return
$.hF=a},
hG(){var s=0,r=A.r(t.H),q,p,o
var $async$hG=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:p=$.eM().gi_()
p.q(0)
if($.tn==null)$.tn=B.aC
q=$.hF
s=q!=null?2:3
break
case 2:q.toString
o=p
s=5
return A.k(A.hJ(q),$async$hG)
case 5:s=4
return A.k(o.al(b),$async$hG)
case 4:case 3:return A.p(null,r)}})
return A.q($async$hG,r)},
vZ(a,b){return{addView:A.a0(a),removeView:A.a0(new A.lE(b))}},
w_(a,b){var s,r=A.a0(new A.lG(b)),q=new A.lH(a)
if(typeof q=="function")A.av(A.ax("Attempting to rewrap a JS function.",null))
s=function(c,d){return function(){return c(d)}}(A.xI,q)
s[$.eL()]=q
return{initializeEngine:r,autoStart:s}},
vY(a){return{runApp:A.a0(new A.lD(a))}},
qc(a){return new v.G.Promise(A.qU(new A.iG(a)))},
qT(a){var s=B.c.am(a)
return A.ja(B.c.am((a-s)*1000),s)},
xH(a,b){var s={}
s.a=null
return new A.p3(s,a,b)},
w7(){var s=new A.ft(A.y(t.N,t.L))
s.hd()
return s},
w9(a){var s
A:{if(B.o===a||B.r===a){s=new A.dC(A.rb("M,2\u201ew\u2211wa2\u03a9q\u2021qb2\u02dbx\u2248xc3 c\xd4j\u2206jd2\xfee\xb4ef2\xfeu\xa8ug2\xfe\xff\u02c6ih3 h\xce\xff\u2202di3 i\xc7c\xe7cj2\xd3h\u02d9hk2\u02c7\xff\u2020tl5 l@l\xfe\xff|l\u02dcnm1~mn3 n\u0131\xff\u222bbo2\xaer\u2030rp2\xacl\xd2lq2\xc6a\xe6ar3 r\u03c0p\u220fps3 s\xd8o\xf8ot2\xa5y\xc1yu3 u\xa9g\u02ddgv2\u02dak\uf8ffkw2\xc2z\xc5zx2\u0152q\u0153qy5 y\xcff\u0192f\u02c7z\u03a9zz5 z\xa5y\u2021y\u2039\xff\u203aw.2\u221av\u25cav;4\xb5m\xcds\xd3m\xdfs/2\xb8z\u03a9z"))
break A}if(B.I===a){s=new A.dC(A.rb(';b1{bc1&cf1[fg1]gm2<m?mn1}nq3/q@q\\qv1@vw3"w?w|wx2#x)xz2(z>y'))
break A}if(B.H===a||B.D===a||B.ac===a){s=new A.dC(A.rb("8a2@q\u03a9qk1&kq3@q\xc6a\xe6aw2<z\xabzx1>xy2\xa5\xff\u2190\xffz5<z\xbby\u0141w\u0142w\u203ay;2\xb5m\xbam"))
break A}s=null}return s},
w8(a){var s
if(a.length===0)return 98784247808
s=B.bx.h(0,a)
return s==null?B.a.gD(a)+98784247808:s},
vP(){var s,r=null,q=A.e([],t.dq),p=A.qd(),o=A.us()
if($.rN)s=928
else s=896
p=new A.fb(new A.i9(q),new A.dO(new A.di(s),!1,!1,B.S,o,p,"/",r,r,r,r,r),A.e([$.aS()],t.cd))
p.ha()
return p},
qd(){var s,r,q,p,o=v.G,n=o.window,m=A.vM(n.navigator)
if(m==null||m.length===0)return B.bm
s=A.e([],t.o)
for(n=m.length,r=0;r<m.length;m.length===n||(0,A.D)(m),++r){q=m[r]
p=new o.Intl.Locale(q)
s.push(new A.cH(p.language,p.script,p.region))}return s},
bA(a,b){if(a==null)return
b.cb(a)},
eJ(a,b,c){if(a==null)return
if(b===$.A)a.$1(c)
else b.dm(a,c)},
us(){var s,r=v.G.document.documentElement
r.toString
s=A.r9(r)
return(s==null?16:s)/16},
yJ(a){var s
A:{if(0===a){s=1
break A}if(1===a){s=4
break A}if(2===a){s=2
break A}s=B.d.fY(1,a)
break A}return s},
t1(a,b,c,d){var s,r=A.at(b)
if(c==null)d.addEventListener(a,r)
else{s=A.a7(A.ab(["passive",c],t.N,t.K))
s.toString
d.addEventListener(a,r,s)}return new A.fv(a,d,r)},
e2(a){var s=B.c.am(a)
return A.ja(B.c.am((a-s)*1000),s)},
un(a,b,c){var s,r=b.ga_(),q=r.a,p=$.a5
if((p==null?$.a5=A.b3():p).b&&J.B(a.offsetX,0)&&J.B(a.offsetY,0))return A.xO(a,q)
if(c==null){p=a.target
p.toString
c=p}if(r.e.contains(c))$.rq().gh1()
if(c!==q){s=q.getBoundingClientRect()
return new A.cL(a.clientX-s.x,a.clientY-s.y)}return new A.cL(a.offsetX,a.offsetY)},
xO(a,b){var s,r,q=a.clientX,p=a.clientY
for(s=b;s.offsetParent!=null;s=r){q-=s.offsetLeft-s.scrollLeft
p-=s.offsetTop-s.scrollTop
r=s.offsetParent
r.toString}return new A.cL(q,p)},
wC(a){var s=new A.n1(A.y(t.N,t.aF),a)
s.he(a)
return s},
yj(a){},
hL(a){var s=v.G.parseFloat(a)
if(isNaN(s))return null
return s},
r9(a){var s,r
if("computedStyleMap" in a){s=a.computedStyleMap().get("font-size")
r=s==null?null:s.value}else r=null
return r==null?A.hL(A.dh(v.G.window,a).getPropertyValue("font-size")):r},
rA(a){var s=a===B.Q?"assertive":"polite",r=A.an(v.G.document,"flt-announcement-"+s),q=r.style
A.z(q,"position","fixed")
A.z(q,"overflow","hidden")
A.z(q,"transform","translate(-99999px, -99999px)")
A.z(q,"width","1px")
A.z(q,"height","1px")
q=A.a7(s)
q.toString
r.setAttribute("aria-live",q)
return r},
b3(){var s,r,q=v.G,p=A.an(q.document,"flt-announcement-host")
q.document.body.append(p)
s=A.rA(B.aq)
r=A.rA(B.Q)
p.append(s)
p.append(r)
q=B.ak.E(0,$.S().ga0())?new A.j2():new A.ms()
return new A.jh(new A.hT(),new A.jm(),new A.na(q),B.G,A.e([],t.eb))},
vQ(a,b){var s=t.S,r=t.fF
r=new A.ji(A.y(s,r),A.y(t.N,s),A.y(s,r),A.e([],t.q),A.e([],t.c))
r.hb(a,b)
return r},
wG(a){var s,r=$.ti
if(r!=null)s=r.a===a
else s=!1
if(s)return r
return $.ti=new A.nb(a,A.y(t.N,t.i),A.e([],t.V),$,$,$,null,null)},
w1(a){return new A.fj(a,A.y(t.N,t.i),A.e([],t.V),$,$,$,null,null)},
bc(a,b,c){A.z(a.style,b,c)},
vI(a,b){var s=new A.iA(a,A.dU(!1,t.ev))
s.h9(a,b)
return s},
rJ(a){var s,r,q
if(a!=null){s=$.uG().c
return A.vI(a,new A.Y(s,A.i(s).i("Y<1>")))}else{s=new A.fh(A.dU(!1,t.ev))
r=v.G
q=r.window.visualViewport
if(q==null)q=r.window
s.b=A.rL(q,"resize",A.at(s.giK()))
return s}},
rM(a){var s,r,q,p="0",o="none"
if(a!=null){A.vN(a)
s=A.a7("custom-element")
s.toString
a.setAttribute("flt-embedding",s)
return new A.iD(a)}else{s=v.G.document.body
s.toString
r=new A.fi(s)
q=A.a7("full-page")
q.toString
s.setAttribute("flt-embedding",q)
r.hq()
A.bc(s,"position","fixed")
A.bc(s,"top",p)
A.bc(s,"right",p)
A.bc(s,"bottom",p)
A.bc(s,"left",p)
A.bc(s,"overflow","hidden")
A.bc(s,"padding",p)
A.bc(s,"margin",p)
A.bc(s,"user-select",o)
A.bc(s,"-webkit-user-select",o)
A.bc(s,"touch-action",o)
return r}},
tm(a,b,c,d){var s=A.an(v.G.document,"style")
if(d!=null)s.nonce=d
s.id=c
b.appendChild(s)
A.yA(s,a,"normal normal 14px sans-serif")},
yA(a,b,c){var s,r,q,p=v.G
a.append(p.document.createTextNode(b+" flt-scene-host {  font: "+c+";}"+b+" flt-semantics input[type=range] {  appearance: none;  -webkit-appearance: none;  width: 100%;  position: absolute;  border: none;  top: 0;  right: 0;  bottom: 0;  left: 0;}"+b+" input::selection {  background-color: transparent;}"+b+" textarea::selection {  background-color: transparent;}"+b+" flt-semantics input,"+b+" flt-semantics textarea,"+b+' flt-semantics [contentEditable="true"] {  caret-color: transparent;}'+b+" .flt-text-editing::placeholder {  opacity: 0;}"+b+":focus { outline: rgb(0, 0, 0) none 0px;}"))
if($.S().ga5()===B.q)a.append(p.document.createTextNode(b+" * {  -webkit-tap-highlight-color: transparent;}"+b+" flt-semantics input[type=range]::-webkit-slider-thumb {  -webkit-appearance: none;}"))
if($.S().ga5()===B.u)a.append(p.document.createTextNode(b+" flt-paragraph,"+b+" flt-span {  line-height: 100%;}"))
if($.S().ga5()===B.y||$.S().ga5()===B.q)a.append(p.document.createTextNode(b+" .transparentTextEditing:-webkit-autofill,"+b+" .transparentTextEditing:-webkit-autofill:hover,"+b+" .transparentTextEditing:-webkit-autofill:focus,"+b+" .transparentTextEditing:-webkit-autofill:active {  opacity: 0 !important;}"))
r=$.S().gcV()
if(B.a.E(r,"Edg/"))try{a.append(p.document.createTextNode(b+" input::-ms-reveal {  display: none;}"))}catch(q){s=A.N(q)
if(s!=null&&t.c0.b(s)&&A.aq(s,"DOMException"))p.window.console.warn(J.b2(s))
else throw q}},
eN:function eN(a){var _=this
_.a=a
_.d=_.c=_.b=null},
i2:function i2(a,b){this.a=a
this.b=b},
i6:function i6(a){this.a=a},
i7:function i7(a){this.a=a},
i3:function i3(a){this.a=a},
i4:function i4(a){this.a=a},
i5:function i5(a){this.a=a},
i9:function i9(a){this.a=a},
p4:function p4(){},
ne:function ne(a,b,c,d,e){var _=this
_.a=a
_.c=b
_.d=c
_.e=d
_.f=e
_.w=_.r=null},
nf:function nf(){},
ng:function ng(){},
nh:function nh(){},
cg:function cg(a,b,c){this.a=a
this.b=b
this.c=c},
dY:function dY(a,b,c){this.a=a
this.b=b
this.c=c},
c4:function c4(a,b,c){this.a=a
this.b=b
this.c=c},
iv:function iv(){},
ik:function ik(a,b){var _=this
_.e=null
_.f=$
_.r=a
_.a=$
_.d=b},
il:function il(){},
im:function im(){},
io:function io(a){this.a=a},
eV:function eV(){},
cy:function cy(a,b){var _=this
_.a=a
_.d=_.c=null
_.e=!1
_.f=-1
_.r=$
_.w=b
_.y=null},
cz:function cz(a,b,c){var _=this
_.Q=a
_.a=b
_.d=_.c=null
_.e=!1
_.f=-1
_.r=$
_.w=c
_.y=null},
dd:function dd(){},
ip:function ip(a,b,c){this.a=a
this.b=b
this.c=c},
cb:function cb(a){this.a=a},
cd:function cd(a){this.a=a},
eZ:function eZ(a){this.a=a},
f4:function f4(a,b,c){this.c=a
this.d=b
this.$ti=c},
mv:function mv(a,b){this.a=a
this.b=b},
mw:function mw(a,b){this.a=a
this.b=b},
ca:function ca(a,b,c,d){var _=this
_.a=a
_.b=b
_.d=c
_.e=$
_.f=d},
mB:function mB(a,b){this.a=a
this.c=b},
mC:function mC(a,b){this.a=a
this.b=b},
cc:function cc(a,b,c,d,e){var _=this
_.x=a
_.a=b
_.b=c
_.d=d
_.e=$
_.f=e},
n0:function n0(){},
cT:function cT(){},
fR:function fR(){},
dX:function dX(){},
fD:function fD(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
fF:function fF(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
nl:function nl(){},
bY:function bY(a,b){this.a=a
this.b=b},
lF:function lF(){this.b=null},
fa:function fa(){},
j5:function j5(a){this.a=a},
j8:function j8(){},
q7:function q7(){},
fk:function fk(a,b){this.a=a
this.b=b},
lO:function lO(a){this.a=a},
lN:function lN(a,b){this.a=a
this.b=b},
lM:function lM(a,b){this.a=a
this.b=b},
j9:function j9(){},
nZ:function nZ(){},
j6:function j6(){},
f6:function f6(a,b,c){this.a=a
this.b=b
this.c=c},
dg:function dg(a,b){this.a=a
this.b=b},
pH:function pH(a){this.a=a},
pB:function pB(){},
cj:function cj(a,b){this.a=a
this.b=-1
this.$ti=b},
e9:function e9(a,b){this.a=a
this.$ti=b},
cE:function cE(a,b){this.a=a
this.b=b},
c5:function c5(a,b){this.a=a
this.b=b},
dn:function dn(a){this.a=a},
pK:function pK(a){this.a=a},
pL:function pL(a){this.a=a},
pM:function pM(){},
pJ:function pJ(){},
ay:function ay(){},
fg:function fg(){},
dl:function dl(){},
dm:function dm(){},
da:function da(){},
c1:function c1(a,b){this.a=a
this.b=b},
pV:function pV(){},
pW:function pW(){},
lE:function lE(a){this.a=a},
lG:function lG(a){this.a=a},
lH:function lH(a){this.a=a},
lD:function lD(a){this.a=a},
iG:function iG(a){this.a=a},
iE:function iE(a){this.a=a},
iF:function iF(a){this.a=a},
pp:function pp(){},
pq:function pq(){},
pr:function pr(){},
ps:function ps(){},
pt:function pt(){},
pu:function pu(){},
pv:function pv(){},
pw:function pw(){},
p3:function p3(a,b,c){this.a=a
this.b=b
this.c=c},
ft:function ft(a){this.a=$
this.b=a},
m3:function m3(a){this.a=a},
m4:function m4(a){this.a=a},
m5:function m5(a){this.a=a},
m6:function m6(a){this.a=a},
b4:function b4(a){this.a=a},
m7:function m7(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.f=d
_.r=e},
md:function md(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
me:function me(a){this.a=a},
mf:function mf(a,b,c){this.a=a
this.b=b
this.c=c},
mg:function mg(a,b){this.a=a
this.b=b},
m9:function m9(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
ma:function ma(a,b,c){this.a=a
this.b=b
this.c=c},
mb:function mb(a,b){this.a=a
this.b=b},
mc:function mc(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
m8:function m8(a,b,c){this.a=a
this.b=b
this.c=c},
mh:function mh(a,b){this.a=a
this.b=b},
f_:function f_(){},
fb:function fb(a,b,c){var _=this
_.a=$
_.b=a
_.c=b
_.f=c
_.z=_.w=_.r=$
_.ok=_.k4=_.k1=null},
jg:function jg(a){this.a=a},
jc:function jc(a){this.a=a},
je:function je(a,b){this.a=a
this.b=b},
jf:function jf(){},
jd:function jd(a){this.a=a},
dO:function dO(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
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
mx:function mx(a){this.a=a},
i8:function i8(){},
h8:function h8(a,b,c,d){var _=this
_.c=a
_.d=b
_.r=_.f=_.e=$
_.a=c
_.b=d},
nT:function nT(a){this.a=a},
nS:function nS(a){this.a=a},
nU:function nU(a){this.a=a},
fw:function fw(a){this.a=a},
mp:function mp(a){this.a=a},
mq:function mq(a,b){this.a=a
this.b=b},
co:function co(a,b){this.a=a
this.b=b},
h0:function h0(a,b,c){var _=this
_.a=a
_.b=b
_.c=null
_.d=c
_.e=null
_.x=_.w=_.r=_.f=$},
nE:function nE(a){this.a=a},
nF:function nF(a){this.a=a},
nG:function nG(a){this.a=a},
nH:function nH(a){this.a=a},
fL:function fL(a,b,c,d,e,f,g){var _=this
_.c=a
_.d=b
_.e=c
_.f=d
_.r=e
_.w=f
_.x=g
_.y=null},
f7:function f7(a,b){this.a=a
this.b=b},
n6:function n6(){this.a=null},
n7:function n7(){},
mX:function mX(a,b,c){var _=this
_.a=null
_.b=a
_.d=b
_.e=c
_.f=$},
eW:function eW(){this.a=null
this.c=!1},
mZ:function mZ(){},
fv:function fv(a,b,c){this.a=a
this.b=b
this.c=c},
nQ:function nQ(){},
nR:function nR(a){this.a=a},
oV:function oV(){},
oW:function oW(a){this.a=a},
b9:function b9(a,b){this.a=a
this.b=b},
cV:function cV(){this.a=0},
op:function op(a,b,c){var _=this
_.r=a
_.a=b
_.b=c
_.c=null
_.f=_.e=_.d=!1},
or:function or(){},
oq:function oq(a,b,c){this.a=a
this.b=b
this.c=c},
ot:function ot(a){this.a=a},
os:function os(a){this.a=a},
ou:function ou(a){this.a=a},
ov:function ov(a){this.a=a},
ow:function ow(a){this.a=a},
ox:function ox(a){this.a=a},
oy:function oy(a){this.a=a},
cY:function cY(a,b){this.a=null
this.b=a
this.c=b},
oc:function oc(a){this.a=a
this.b=0},
od:function od(a,b){this.a=a
this.b=b},
mY:function mY(){},
qB:function qB(){},
n1:function n1(a,b){this.a=a
this.b=0
this.c=b},
n2:function n2(a){this.a=a},
n3:function n3(a,b,c){this.a=a
this.b=b
this.c=c},
n4:function n4(a){this.a=a},
dR:function dR(){},
eP:function eP(a,b){this.a=a
this.b=b},
hT:function hT(){},
di:function di(a){this.a=a},
dr:function dr(a,b){this.a=a
this.b=b},
jh:function jh(a,b,c,d,e){var _=this
_.a=a
_.b=!1
_.c=b
_.d=c
_.f=d
_.r=null
_.w=e},
jm:function jm(){},
jl:function jl(a){this.a=a},
ji:function ji(a,b,c,d,e){var _=this
_.c=null
_.e=a
_.f=b
_.r=c
_.w=d
_.x=e},
jk:function jk(a){this.a=a},
jj:function jj(a,b){this.a=a
this.b=b},
na:function na(a){this.a=a},
n9:function n9(){},
j2:function j2(){this.b=null
this.a=$},
j3:function j3(a){this.a=a},
ms:function ms(){var _=this
_.c=_.b=null
_.d=0
_.e=!1
_.a=$},
mu:function mu(a){this.a=a},
mt:function mt(a){this.a=a},
nb:function nb(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
mr:function mr(a,b){this.a=a
this.b=b},
mW:function mW(a,b,c){this.a=a
this.b=b
this.c=c},
lT:function lT(){},
lU:function lU(){},
iy:function iy(){},
fj:function fj(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
n5:function n5(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
iI:function iI(){},
lP:function lP(a,b,c,d,e,f,g,h){var _=this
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
jn:function jn(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.x=b
_.Q=c
_.a$=d
_.b$=e
_.c$=f
_.d$=g
_.e$=h},
np:function np(){},
nq:function nq(){},
fl:function fl(){this.f=this.a=$},
eQ:function eQ(a,b){this.a=a
this.b=b},
iA:function iA(a,b){var _=this
_.b=a
_.d=_.c=$
_.e=b},
iB:function iB(a){this.a=a},
iC:function iC(a){this.a=a},
f3:function f3(){},
fh:function fh(a){this.b=$
this.c=a},
f5:function f5(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=$},
j7:function j7(a,b,c,d){var _=this
_.a=a
_.d=b
_.e=c
_.f=d
_.r=null},
iD:function iD(a){this.a=a
this.b=$},
fi:function fi(a){this.a=a},
ff:function ff(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
lL:function lL(a,b){this.a=a
this.b=b},
pm:function pm(){},
nI:function nI(){},
nJ:function nJ(a,b,c){this.a=a
this.b=b
this.c=c},
bC:function bC(){},
hd:function hd(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=$
_.f=!1
_.as=_.z=_.y=_.r=$
_.at=null
_.ch=d},
cD:function cD(a,b,c,d,e){var _=this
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
hb:function hb(){},
hC:function hC(){},
qm:function qm(){},
r1(){return $},
iq(a,b,c){if(t.Q.b(a))return new A.ea(a,b.i("@<0>").J(c).i("ea<1,2>"))
return new A.bZ(a,b.i("@<0>").J(c).i("bZ<1,2>"))},
t0(a){return new A.bE("Field '"+a+"' has been assigned during initialization.")},
qp(a){return new A.bE("Field '"+a+"' has not been initialized.")},
wa(a){return new A.bE("Field '"+a+"' has already been initialized.")},
pQ(a){var s,r=a^48
if(r<=9)return r
s=a|32
if(97<=s&&s<=102)return s-87
return-1},
bt(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
nm(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
eI(a,b,c){return a},
r7(a){var s,r
for(s=$.cs.length,r=0;r<s;++r)if(a===$.cs[r])return!0
return!1},
dW(a,b,c,d){A.aN(b,"start")
if(c!=null){A.aN(c,"end")
if(b>c)A.av(A.ae(b,0,c,"start",null))}return new A.dV(a,b,c,d.i("dV<0>"))},
ad(a,b,c,d){if(t.Q.b(a))return new A.c2(a,b,c.i("@<0>").J(d).i("c2<1,2>"))
return new A.bk(a,b,c.i("@<0>").J(d).i("bk<1,2>"))},
tj(a,b,c){var s="count"
if(t.Q.b(a)){A.ia(b,s)
A.aN(b,s)
return new A.cC(a,b,c.i("cC<0>"))}A.ia(b,s)
A.aN(b,s)
return new A.br(a,b,c.i("br<0>"))},
b5(){return new A.bs("No element")},
rT(){return new A.bs("Too few elements")},
bN:function bN(){},
eT:function eT(a,b){this.a=a
this.$ti=b},
bZ:function bZ(a,b){this.a=a
this.$ti=b},
ea:function ea(a,b){this.a=a
this.$ti=b},
e3:function e3(){},
c_:function c_(a,b){this.a=a
this.$ti=b},
bg:function bg(a,b){this.a=a
this.$ti=b},
is:function is(a,b){this.a=a
this.b=b},
ir:function ir(a){this.a=a},
bE:function bE(a){this.a=a},
cA:function cA(a){this.a=a},
q3:function q3(){},
nc:function nc(){},
m:function m(){},
ac:function ac(){},
dV:function dV(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
b6:function b6(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bk:function bk(a,b,c){this.a=a
this.b=b
this.$ti=c},
c2:function c2(a,b,c){this.a=a
this.b=b
this.$ti=c},
bH:function bH(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
a1:function a1(a,b,c){this.a=a
this.b=b
this.$ti=c},
bx:function bx(a,b,c){this.a=a
this.b=b
this.$ti=c},
h4:function h4(a,b){this.a=a
this.b=b},
br:function br(a,b,c){this.a=a
this.b=b
this.$ti=c},
cC:function cC(a,b,c){this.a=a
this.b=b
this.$ti=c},
fT:function fT(a,b){this.a=a
this.b=b},
c3:function c3(a){this.$ti=a},
f8:function f8(){},
aY:function aY(a,b){this.a=a
this.$ti=b},
b8:function b8(a,b){this.a=a
this.$ti=b},
dk:function dk(){},
fY:function fY(){},
cR:function cR(){},
eE:function eE(){},
iz(){throw A.b(A.V("Cannot modify unmodifiable Map"))},
uD(a){var s=v.mangledGlobalNames[a]
if(s!=null)return s
return"minified:"+a},
uv(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.aU.b(a)},
a(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.b2(a)
return s},
cP(a){var s,r=$.t7
if(r==null)r=$.t7=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
cf(a,b){var s,r=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(r==null)return null
s=r[3]
if(s!=null)return parseInt(a,10)
if(r[2]!=null)return parseInt(a,16)
return null},
n_(a){var s,r
if(!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(a))return null
s=parseFloat(a)
if(isNaN(s)){r=B.a.an(a)
if(r==="NaN"||r==="+NaN"||r==="-NaN")return s
return null}return s},
fN(a){var s,r,q,p
if(a instanceof A.n)return A.aI(A.b_(a),null)
s=J.ct(a)
if(s===B.aO||s===B.aQ||t.ak.b(a)){r=B.V(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.aI(A.b_(a),null)},
te(a){var s,r,q
if(a==null||typeof a=="number"||A.pn(a))return J.b2(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.c0)return a.l(0)
if(a instanceof A.cZ)return a.eE(!0)
s=$.vl()
for(r=0;r<1;++r){q=s[r].kT(a)
if(q!=null)return q}return"Instance of '"+A.fN(a)+"'"},
wx(){if(!!self.location)return self.location.href
return null},
t6(a){var s,r,q,p,o=a.length
if(o<=500)return String.fromCharCode.apply(null,a)
for(s="",r=0;r<o;r=q){q=r+500
p=q<o?q:o
s+=String.fromCharCode.apply(null,a.slice(r,p))}return s},
wz(a){var s,r,q,p=A.e([],t.t)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.D)(a),++r){q=a[r]
if(!A.po(q))throw A.b(A.d6(q))
if(q<=65535)p.push(q)
else if(q<=1114111){p.push(55296+(B.d.bP(q-65536,10)&1023))
p.push(56320+(q&1023))}else throw A.b(A.d6(q))}return A.t6(p)},
tf(a){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(!A.po(q))throw A.b(A.d6(q))
if(q<0)throw A.b(A.d6(q))
if(q>65535)return A.wz(a)}return A.t6(a)},
wA(a,b,c){var s,r,q,p
if(c<=500&&b===0&&c===a.length)return String.fromCharCode.apply(null,a)
for(s=b,r="";s<c;s=q){q=s+500
p=q<c?q:c
r+=String.fromCharCode.apply(null,a.subarray(s,p))}return r},
as(a){var s
if(0<=a){if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.d.bP(s,10)|55296)>>>0,s&1023|56320)}}throw A.b(A.ae(a,0,1114111,null,null))},
aH(a){if(a.date===void 0)a.date=new Date(a.a)
return a.date},
fM(a){return a.c?A.aH(a).getUTCFullYear()+0:A.aH(a).getFullYear()+0},
tc(a){return a.c?A.aH(a).getUTCMonth()+1:A.aH(a).getMonth()+1},
t8(a){return a.c?A.aH(a).getUTCDate()+0:A.aH(a).getDate()+0},
t9(a){return a.c?A.aH(a).getUTCHours()+0:A.aH(a).getHours()+0},
tb(a){return a.c?A.aH(a).getUTCMinutes()+0:A.aH(a).getMinutes()+0},
td(a){return a.c?A.aH(a).getUTCSeconds()+0:A.aH(a).getSeconds()+0},
ta(a){return a.c?A.aH(a).getUTCMilliseconds()+0:A.aH(a).getMilliseconds()+0},
wy(a){var s=a.$thrownJsError
if(s==null)return null
return A.aK(s)},
tg(a,b){var s
if(a.$thrownJsError==null){s=new Error()
A.a2(a,s)
a.$thrownJsError=s
s.stack=b.l(0)}},
r2(a,b){var s,r="index"
if(!A.po(b))return new A.aT(!0,b,r,null)
s=J.W(a)
if(b<0||b>=s)return A.fn(b,s,a,null,r)
return A.fO(b,r)},
yQ(a,b,c){if(a>c)return A.ae(a,0,c,"start",null)
if(b!=null)if(b<a||b>c)return A.ae(b,a,c,"end",null)
return new A.aT(!0,b,"end",null)},
d6(a){return new A.aT(!0,a,null,null)},
b(a){return A.a2(a,new Error())},
a2(a,b){var s
if(a==null)a=new A.bu()
b.dartException=a
s=A.zj
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
zj(){return J.b2(this.dartException)},
av(a,b){throw A.a2(a,b==null?new Error():b)},
Z(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.av(A.xS(a,b,c),s)},
xS(a,b,c){var s,r,q,p,o,n,m,l,k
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
return new A.dZ("'"+s+"': Cannot "+o+" "+l+k+n)},
D(a){throw A.b(A.a4(a))},
bv(a){var s,r,q,p,o,n
a=A.uA(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.e([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.nr(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
ns(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
tq(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
qn(a,b){var s=b==null,r=s?null:b.method
return new A.fr(a,r,s?null:b.receiver)},
N(a){if(a==null)return new A.mz(a)
if(a instanceof A.dj)return A.bW(a,a.a)
if(typeof a!=="object")return a
if("dartException" in a)return A.bW(a,a.dartException)
return A.yy(a)},
bW(a,b){if(t.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
yy(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.d.bP(r,16)&8191)===10)switch(q){case 438:return A.bW(a,A.qn(A.a(s)+" (Error "+q+")",null))
case 445:case 5007:A.a(s)
return A.bW(a,new A.dL())}}if(a instanceof TypeError){p=$.uP()
o=$.uQ()
n=$.uR()
m=$.uS()
l=$.uV()
k=$.uW()
j=$.uU()
$.uT()
i=$.uY()
h=$.uX()
g=p.ad(s)
if(g!=null)return A.bW(a,A.qn(s,g))
else{g=o.ad(s)
if(g!=null){g.method="call"
return A.bW(a,A.qn(s,g))}else if(n.ad(s)!=null||m.ad(s)!=null||l.ad(s)!=null||k.ad(s)!=null||j.ad(s)!=null||m.ad(s)!=null||i.ad(s)!=null||h.ad(s)!=null)return A.bW(a,new A.dL())}return A.bW(a,new A.fX(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.dT()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.bW(a,new A.aT(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.dT()
return a},
aK(a){var s
if(a instanceof A.dj)return a.b
if(a==null)return new A.ep(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.ep(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
eK(a){if(a==null)return J.aC(a)
if(typeof a=="object")return A.cP(a)
return J.aC(a)},
yI(a){if(typeof a=="number")return B.c.gD(a)
if(a instanceof A.et)return A.cP(a)
if(a instanceof A.cZ)return a.gD(a)
return A.eK(a)},
ur(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.j(0,a[s],a[r])}return b},
y6(a,b,c,d,e,f){switch(b){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.b(A.ag("Unsupported number of arguments for wrapped closure"))},
d7(a,b){var s=a.$identity
if(!!s)return s
s=A.yK(a,b)
a.$identity=s
return s},
yK(a,b){var s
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
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.y6)},
vF(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.ni().constructor.prototype):Object.create(new A.db(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.rH(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.vB(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.rH(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
vB(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.b("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.vw)}throw A.b("Error in functionType of tearoff")},
vC(a,b,c,d){var s=A.rF
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
rH(a,b,c,d){if(c)return A.vE(a,b,d)
return A.vC(b.length,d,a,b)},
vD(a,b,c,d){var s=A.rF,r=A.vx
switch(b?-1:a){case 0:throw A.b(new A.fS("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
vE(a,b,c){var s,r
if($.rD==null)$.rD=A.rC("interceptor")
if($.rE==null)$.rE=A.rC("receiver")
s=b.length
r=A.vD(s,c,a,b)
return r},
r_(a){return A.vF(a)},
vw(a,b){return A.ey(v.typeUniverse,A.b_(a.a),b)},
rF(a){return a.a},
vx(a){return a.b},
rC(a){var s,r,q,p=new A.db("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.b(A.ax("Field name "+a+" not found.",null))},
ut(a){return v.getIsolateTag(a)},
q8(){return v.G},
Ay(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
z7(a){var s,r,q,p,o,n=$.uu.$1(a),m=$.pI[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.pX[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=$.uj.$2(a,n)
if(q!=null){m=$.pI[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.pX[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.q2(s)
$.pI[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.pX[n]=s
return s}if(p==="-"){o=A.q2(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.ux(a,s)
if(p==="*")throw A.b(A.tr(n))
if(v.leafTags[n]===true){o=A.q2(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.ux(a,s)},
ux(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.r8(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
q2(a){return J.r8(a,!1,null,!!a.$iaF)},
z9(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.q2(s)
else return J.r8(s,c,null,null)},
z2(){if(!0===$.r4)return
$.r4=!0
A.z3()},
z3(){var s,r,q,p,o,n,m,l
$.pI=Object.create(null)
$.pX=Object.create(null)
A.z1()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.uy.$1(o)
if(n!=null){m=A.z9(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
z1(){var s,r,q,p,o,n,m=B.av()
m=A.d5(B.aw,A.d5(B.ax,A.d5(B.W,A.d5(B.W,A.d5(B.ay,A.d5(B.az,A.d5(B.aA(B.V),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.uu=new A.pR(p)
$.uj=new A.pS(o)
$.uy=new A.pT(n)},
d5(a,b){return a(b)||b},
x7(a,b){var s
for(s=0;s<a.length;++s)if(!J.B(a[s],b[s]))return!1
return!0},
yO(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
rZ(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.b(A.aa("Illegal RegExp pattern ("+String(o)+")",a,null))},
zf(a,b,c){var s=a.indexOf(b,c)
return s>=0},
yR(a){if(a.indexOf("$",0)>=0)return a.replace(/\$/g,"$$$$")
return a},
uA(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
au(a,b,c){var s=A.zg(a,b,c)
return s},
zg(a,b,c){var s,r,q
if(b===""){if(a==="")return c
s=a.length
for(r=c,q=0;q<s;++q)r=r+a[q]+c
return r.charCodeAt(0)==0?r:r}if(a.indexOf(b,0)<0)return a
if(a.length<500||c.indexOf("$",0)>=0)return a.split(b).join(c)
return a.replace(new RegExp(A.uA(b),"g"),A.yR(c))},
ui(a){return a},
aL(a,b,c,d){var s,r,q,p,o,n,m
for(s=b.eO(0,a),s=new A.h6(s.a,s.b,s.c),r=t.F,q=0,p="";s.m();){o=s.d
if(o==null)o=r.a(o)
n=o.b
m=n.index
p=p+A.a(A.ui(B.a.p(a,q,m)))+A.a(c.$1(o))
q=m+n[0].length}s=p+A.a(A.ui(B.a.ai(a,q)))
return s.charCodeAt(0)==0?s:s},
zh(a,b,c,d){var s=a.indexOf(b,d)
if(s<0)return a
return A.uC(a,s,s+b.length,c)},
uC(a,b,c,d){return a.substring(0,b)+d+a.substring(c)},
R:function R(a,b){this.a=a
this.b=b},
hr:function hr(a,b){this.a=a
this.b=b},
cq:function cq(a,b,c){this.a=a
this.b=b
this.c=c},
el:function el(a,b,c){this.a=a
this.b=b
this.c=c},
em:function em(a,b,c){this.a=a
this.b=b
this.c=c},
en:function en(a){this.a=a},
cB:function cB(){},
a_:function a_(a,b,c){this.a=a
this.b=b
this.$ti=c},
cm:function cm(a,b){this.a=a
this.$ti=b},
bQ:function bQ(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
dp:function dp(a,b){this.a=a
this.$ti=b},
de:function de(){},
bh:function bh(a,b,c){this.a=a
this.b=b
this.$ti=c},
dq:function dq(a,b){this.a=a
this.$ti=b},
dS:function dS(){},
nr:function nr(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
dL:function dL(){},
fr:function fr(a,b,c){this.a=a
this.b=b
this.c=c},
fX:function fX(a){this.a=a},
mz:function mz(a){this.a=a},
dj:function dj(a,b){this.a=a
this.b=b},
ep:function ep(a){this.a=a
this.b=null},
c0:function c0(){},
iw:function iw(){},
ix:function ix(){},
nn:function nn(){},
ni:function ni(){},
db:function db(a,b){this.a=a
this.b=b},
fS:function fS(a){this.a=a},
aM:function aM(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
lY:function lY(a,b){this.a=a
this.b=b},
lX:function lX(a){this.a=a},
mi:function mi(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
ah:function ah(a,b){this.a=a
this.$ti=b},
dy:function dy(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
aU:function aU(a,b){this.a=a
this.$ti=b},
cG:function cG(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
dx:function dx(a,b){this.a=a
this.$ti=b},
fu:function fu(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
c9:function c9(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
pR:function pR(a){this.a=a},
pS:function pS(a){this.a=a},
pT:function pT(a){this.a=a},
cZ:function cZ(){},
ho:function ho(){},
hp:function hp(){},
hq:function hq(){},
lV:function lV(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=null},
eg:function eg(a){this.b=a},
h5:function h5(a,b,c){this.a=a
this.b=b
this.c=c},
h6:function h6(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
fV:function fV(a,b){this.a=a
this.c=b},
qL:function qL(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
zi(a){throw A.a2(A.t0(a),new Error())},
a8(){throw A.a2(A.qp(""),new Error())},
ra(){throw A.a2(A.wa(""),new Error())},
a3(){throw A.a2(A.t0(""),new Error())},
wX(){var s=new A.h9("")
return s.b=s},
e4(a){var s=new A.h9(a)
return s.b=s},
h9:function h9(a){this.a=a
this.b=null},
p5(a,b,c){},
u0(a){return a},
wh(a,b,c){var s
A.p5(a,b,c)
s=new DataView(a,b)
return s},
wi(a){return new Int8Array(a)},
wj(a){return new Uint16Array(a)},
wk(a){return new Uint8Array(a)},
wl(a,b,c){A.p5(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
bz(a,b,c){if(a>>>0!==a||a>=c)throw A.b(A.r2(b,a))},
xN(a,b,c){var s
if(!(a>>>0!==a))s=b>>>0!==b||a>b||b>c
else s=!0
if(s)throw A.b(A.yQ(a,b,c))
return b},
cJ:function cJ(){},
cI:function cI(){},
dI:function dI(){},
hz:function hz(a){this.a=a},
dG:function dG(){},
cK:function cK(){},
dH:function dH(){},
aG:function aG(){},
fx:function fx(){},
fy:function fy(){},
fz:function fz(){},
fA:function fA(){},
fB:function fB(){},
dJ:function dJ(){},
fC:function fC(){},
dK:function dK(){},
bl:function bl(){},
eh:function eh(){},
ei:function ei(){},
ej:function ej(){},
ek:function ek(){},
qC(a,b){var s=b.c
return s==null?b.c=A.ew(a,"M",[b.x]):s},
th(a){var s=a.w
if(s===6||s===7)return A.th(a.x)
return s===11||s===12},
wF(a){return a.as},
za(a,b){var s,r=b.length
for(s=0;s<r;++s)if(!a[s].b(b[s]))return!1
return!0},
aj(a){return A.oL(v.typeUniverse,a,!1)},
cr(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.cr(a1,s,a3,a4)
if(r===s)return a2
return A.tJ(a1,r,!0)
case 7:s=a2.x
r=A.cr(a1,s,a3,a4)
if(r===s)return a2
return A.tI(a1,r,!0)
case 8:q=a2.y
p=A.d4(a1,q,a3,a4)
if(p===q)return a2
return A.ew(a1,a2.x,p)
case 9:o=a2.x
n=A.cr(a1,o,a3,a4)
m=a2.y
l=A.d4(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.qM(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.d4(a1,j,a3,a4)
if(i===j)return a2
return A.tK(a1,k,i)
case 11:h=a2.x
g=A.cr(a1,h,a3,a4)
f=a2.y
e=A.yu(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.tH(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.d4(a1,d,a3,a4)
o=a2.x
n=A.cr(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.qN(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.b(A.bX("Attempted to substitute unexpected RTI kind "+a0))}},
d4(a,b,c,d){var s,r,q,p,o=b.length,n=A.oU(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.cr(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
yv(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.oU(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.cr(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
yu(a,b,c,d){var s,r=b.a,q=A.d4(a,r,c,d),p=b.b,o=A.d4(a,p,c,d),n=b.c,m=A.yv(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.hf()
s.a=q
s.b=o
s.c=m
return s},
e(a,b){a[v.arrayRti]=b
return a},
r0(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.yY(s)
return a.$S()}return null},
z4(a,b){var s
if(A.th(b))if(a instanceof A.c0){s=A.r0(a)
if(s!=null)return s}return A.b_(a)},
b_(a){if(a instanceof A.n)return A.i(a)
if(Array.isArray(a))return A.ai(a)
return A.qV(J.ct(a))},
ai(a){var s=a[v.arrayRti],r=t.r
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
i(a){var s=a.$ti
return s!=null?s:A.qV(a)},
qV(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.y3(a,s)},
y3(a,b){var s=a instanceof A.c0?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.xh(v.typeUniverse,s.name)
b.$ccache=r
return r},
yY(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.oL(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
pP(a){return A.aB(A.i(a))},
qY(a){var s
if(a instanceof A.cZ)return a.e6()
s=a instanceof A.c0?A.r0(a):null
if(s!=null)return s
if(t.dm.b(a))return J.ry(a).a
if(Array.isArray(a))return A.ai(a)
return A.b_(a)},
aB(a){var s=a.r
return s==null?a.r=new A.et(a):s},
yS(a,b){var s,r,q=b,p=q.length
if(p===0)return t.bQ
s=A.ey(v.typeUniverse,A.qY(q[0]),"@<0>")
for(r=1;r<p;++r)s=A.tL(v.typeUniverse,s,A.qY(q[r]))
return A.ey(v.typeUniverse,s,a)},
aR(a){return A.aB(A.oL(v.typeUniverse,a,!1))},
y2(a){var s=this
s.b=A.ys(s)
return s.b(a)},
ys(a){var s,r,q,p
if(a===t.K)return A.yc
if(A.cu(a))return A.yg
s=a.w
if(s===6)return A.xY
if(s===1)return A.u6
if(s===7)return A.y7
r=A.yr(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.cu)){a.f="$i"+q
if(q==="v")return A.ya
if(a===t.m)return A.y9
return A.yf}}else if(s===10){p=A.yO(a.x,a.y)
return p==null?A.u6:p}return A.xW},
yr(a){if(a.w===8){if(a===t.S)return A.po
if(a===t.i||a===t.n)return A.yb
if(a===t.N)return A.ye
if(a===t.y)return A.pn}return null},
y1(a){var s=this,r=A.xV
if(A.cu(s))r=A.xF
else if(s===t.K)r=A.xE
else if(A.d8(s)){r=A.xX
if(s===t.h6)r=A.xD
else if(s===t.dk)r=A.bT
else if(s===t.fQ)r=A.xA
else if(s===t.cg)r=A.O
else if(s===t.cD)r=A.hE
else if(s===t.bX)r=A.tX}else if(s===t.S)r=A.xC
else if(s===t.N)r=A.aP
else if(s===t.y)r=A.oZ
else if(s===t.n)r=A.ba
else if(s===t.i)r=A.xB
else if(s===t.m)r=A.aZ
s.a=r
return s.a(a)},
xW(a){var s=this
if(a==null)return A.d8(s)
return A.z6(v.typeUniverse,A.z4(a,s),s)},
xY(a){if(a==null)return!0
return this.x.b(a)},
yf(a){var s,r=this
if(a==null)return A.d8(r)
s=r.f
if(a instanceof A.n)return!!a[s]
return!!J.ct(a)[s]},
ya(a){var s,r=this
if(a==null)return A.d8(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.n)return!!a[s]
return!!J.ct(a)[s]},
y9(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.n)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
u5(a){if(typeof a=="object"){if(a instanceof A.n)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
xV(a){var s=this
if(a==null){if(A.d8(s))return a}else if(s.b(a))return a
throw A.a2(A.u1(a,s),new Error())},
xX(a){var s=this
if(a==null||s.b(a))return a
throw A.a2(A.u1(a,s),new Error())},
u1(a,b){return new A.eu("TypeError: "+A.tx(a,A.aI(b,null)))},
tx(a,b){return A.fc(a)+": type '"+A.aI(A.qY(a),null)+"' is not a subtype of type '"+b+"'"},
aO(a,b){return new A.eu("TypeError: "+A.tx(a,b))},
y7(a){var s=this
return s.x.b(a)||A.qC(v.typeUniverse,s).b(a)},
yc(a){return a!=null},
xE(a){if(a!=null)return a
throw A.a2(A.aO(a,"Object"),new Error())},
yg(a){return!0},
xF(a){return a},
u6(a){return!1},
pn(a){return!0===a||!1===a},
oZ(a){if(!0===a)return!0
if(!1===a)return!1
throw A.a2(A.aO(a,"bool"),new Error())},
xA(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.a2(A.aO(a,"bool?"),new Error())},
xB(a){if(typeof a=="number")return a
throw A.a2(A.aO(a,"double"),new Error())},
hE(a){if(typeof a=="number")return a
if(a==null)return a
throw A.a2(A.aO(a,"double?"),new Error())},
po(a){return typeof a=="number"&&Math.floor(a)===a},
xC(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.a2(A.aO(a,"int"),new Error())},
xD(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.a2(A.aO(a,"int?"),new Error())},
yb(a){return typeof a=="number"},
ba(a){if(typeof a=="number")return a
throw A.a2(A.aO(a,"num"),new Error())},
O(a){if(typeof a=="number")return a
if(a==null)return a
throw A.a2(A.aO(a,"num?"),new Error())},
ye(a){return typeof a=="string"},
aP(a){if(typeof a=="string")return a
throw A.a2(A.aO(a,"String"),new Error())},
bT(a){if(typeof a=="string")return a
if(a==null)return a
throw A.a2(A.aO(a,"String?"),new Error())},
aZ(a){if(A.u5(a))return a
throw A.a2(A.aO(a,"JSObject"),new Error())},
tX(a){if(a==null)return a
if(A.u5(a))return a
throw A.a2(A.aO(a,"JSObject?"),new Error())},
ue(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.aI(a[q],b)
return s},
ym(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.ue(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.aI(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
u3(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=", ",a0=null
if(a3!=null){s=a3.length
if(a2==null)a2=A.e([],t.s)
else a0=a2.length
r=a2.length
for(q=s;q>0;--q)a2.push("T"+(r+q))
for(p=t.X,o="<",n="",q=0;q<s;++q,n=a){o=o+n+a2[a2.length-1-q]
m=a3[q]
l=m.w
if(!(l===2||l===3||l===4||l===5||m===p))o+=" extends "+A.aI(m,a2)}o+=">"}else o=""
p=a1.x
k=a1.y
j=k.a
i=j.length
h=k.b
g=h.length
f=k.c
e=f.length
d=A.aI(p,a2)
for(c="",b="",q=0;q<i;++q,b=a)c+=b+A.aI(j[q],a2)
if(g>0){c+=b+"["
for(b="",q=0;q<g;++q,b=a)c+=b+A.aI(h[q],a2)
c+="]"}if(e>0){c+=b+"{"
for(b="",q=0;q<e;q+=3,b=a){c+=b
if(f[q+1])c+="required "
c+=A.aI(f[q+2],a2)+" "+f[q]}c+="}"}if(a0!=null){a2.toString
a2.length=a0}return o+"("+c+") => "+d},
aI(a,b){var s,r,q,p,o,n,m=a.w
if(m===5)return"erased"
if(m===2)return"dynamic"
if(m===3)return"void"
if(m===1)return"Never"
if(m===4)return"any"
if(m===6){s=a.x
r=A.aI(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(m===7)return"FutureOr<"+A.aI(a.x,b)+">"
if(m===8){p=A.yx(a.x)
o=a.y
return o.length>0?p+("<"+A.ue(o,b)+">"):p}if(m===10)return A.ym(a,b)
if(m===11)return A.u3(a,b,null)
if(m===12)return A.u3(a.x,b,a.y)
if(m===13){n=a.x
return b[b.length-1-n]}return"?"},
yx(a){var s=v.mangledGlobalNames[a]
if(s!=null)return s
return"minified:"+a},
xi(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
xh(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.oL(a,b,!1)
else if(typeof m=="number"){s=m
r=A.ex(a,5,"#")
q=A.oU(s)
for(p=0;p<s;++p)q[p]=r
o=A.ew(a,b,q)
n[b]=o
return o}else return m},
xg(a,b){return A.tU(a.tR,b)},
xf(a,b){return A.tU(a.eT,b)},
oL(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.tD(A.tB(a,null,b,!1))
r.set(b,s)
return s},
ey(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.tD(A.tB(a,b,c,!0))
q.set(c,r)
return r},
tL(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.qM(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
bS(a,b){b.a=A.y1
b.b=A.y2
return b},
ex(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.aV(null,null)
s.w=b
s.as=c
r=A.bS(a,s)
a.eC.set(c,r)
return r},
tJ(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.xd(a,b,r,c)
a.eC.set(r,s)
return s},
xd(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.cu(b))if(!(b===t.b||b===t.u))if(s!==6)r=s===7&&A.d8(b.x)
if(r)return b
else if(s===1)return t.b}q=new A.aV(null,null)
q.w=6
q.x=b
q.as=c
return A.bS(a,q)},
tI(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.xb(a,b,r,c)
a.eC.set(r,s)
return s},
xb(a,b,c,d){var s,r
if(d){s=b.w
if(A.cu(b)||b===t.K)return b
else if(s===1)return A.ew(a,"M",[b])
else if(b===t.b||b===t.u)return t.bH}r=new A.aV(null,null)
r.w=7
r.x=b
r.as=c
return A.bS(a,r)},
xe(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.aV(null,null)
s.w=13
s.x=b
s.as=q
r=A.bS(a,s)
a.eC.set(q,r)
return r},
ev(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
xa(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
ew(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.ev(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.aV(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.bS(a,r)
a.eC.set(p,q)
return q},
qM(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.ev(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.aV(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.bS(a,o)
a.eC.set(q,n)
return n},
tK(a,b,c){var s,r,q="+"+(b+"("+A.ev(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.aV(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.bS(a,s)
a.eC.set(q,r)
return r},
tH(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.ev(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.ev(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.xa(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.aV(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.bS(a,p)
a.eC.set(r,o)
return o},
qN(a,b,c,d){var s,r=b.as+("<"+A.ev(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.xc(a,b,c,r,d)
a.eC.set(r,s)
return s},
xc(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.oU(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.cr(a,b,r,0)
m=A.d4(a,c,r,0)
return A.qN(a,n,m,c!==m)}}l=new A.aV(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.bS(a,l)},
tB(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
tD(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.x2(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.tC(a,r,l,k,!1)
else if(q===46)r=A.tC(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.cp(a.u,a.e,k.pop()))
break
case 94:k.push(A.xe(a.u,k.pop()))
break
case 35:k.push(A.ex(a.u,5,"#"))
break
case 64:k.push(A.ex(a.u,2,"@"))
break
case 126:k.push(A.ex(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.x4(a,k)
break
case 38:A.x3(a,k)
break
case 63:p=a.u
k.push(A.tJ(p,A.cp(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.tI(p,A.cp(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.x1(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.tE(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.x6(a.u,a.e,o)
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
return A.cp(a.u,a.e,m)},
x2(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
tC(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.xi(s,o.x)[p]
if(n==null)A.av('No "'+p+'" in "'+A.wF(o)+'"')
d.push(A.ey(s,o,n))}else d.push(p)
return m},
x4(a,b){var s,r=a.u,q=A.tA(a,b),p=b.pop()
if(typeof p=="string")b.push(A.ew(r,p,q))
else{s=A.cp(r,a.e,p)
switch(s.w){case 11:b.push(A.qN(r,s,q,a.n))
break
default:b.push(A.qM(r,s,q))
break}}},
x1(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.tA(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.cp(p,a.e,o)
q=new A.hf()
q.a=s
q.b=n
q.c=m
b.push(A.tH(p,r,q))
return
case-4:b.push(A.tK(p,b.pop(),s))
return
default:throw A.b(A.bX("Unexpected state under `()`: "+A.a(o)))}},
x3(a,b){var s=b.pop()
if(0===s){b.push(A.ex(a.u,1,"0&"))
return}if(1===s){b.push(A.ex(a.u,4,"1&"))
return}throw A.b(A.bX("Unexpected extended operation "+A.a(s)))},
tA(a,b){var s=b.splice(a.p)
A.tE(a.u,a.e,s)
a.p=b.pop()
return s},
cp(a,b,c){if(typeof c=="string")return A.ew(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.x5(a,b,c)}else return c},
tE(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.cp(a,b,c[s])},
x6(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.cp(a,b,c[s])},
x5(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.b(A.bX("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.b(A.bX("Bad index "+c+" for "+b.l(0)))},
z6(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.af(a,b,null,c,null)
r.set(c,s)}return s},
af(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.cu(d))return!0
s=b.w
if(s===4)return!0
if(A.cu(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.af(a,c[b.x],c,d,e))return!0
q=d.w
p=t.b
if(b===p||b===t.u){if(q===7)return A.af(a,b,c,d.x,e)
return d===p||d===t.u||q===6}if(d===t.K){if(s===7)return A.af(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.af(a,b.x,c,d,e))return!1
return A.af(a,A.qC(a,b),c,d,e)}if(s===6)return A.af(a,p,c,d,e)&&A.af(a,b.x,c,d,e)
if(q===7){if(A.af(a,b,c,d.x,e))return!0
return A.af(a,b,c,A.qC(a,d),e)}if(q===6)return A.af(a,b,c,p,e)||A.af(a,b,c,d.x,e)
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
if(!A.af(a,j,c,i,e)||!A.af(a,i,e,j,c))return!1}return A.u4(a,b.x,c,d.x,e)}if(q===11){if(b===t.L)return!0
if(p)return!1
return A.u4(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.y8(a,b,c,d,e)}if(o&&q===10)return A.yd(a,b,c,d,e)
return!1},
u4(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.af(a3,a4.x,a5,a6.x,a7))return!1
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
if(!A.af(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.af(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.af(a3,k[h],a7,g,a5))return!1}f=s.c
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
if(!A.af(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
y8(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.ey(a,b,r[o])
return A.tW(a,p,null,c,d.y,e)}return A.tW(a,b.y,null,c,d.y,e)},
tW(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.af(a,b[s],d,e[s],f))return!1
return!0},
yd(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.af(a,r[s],c,q[s],e))return!1
return!0},
d8(a){var s=a.w,r=!0
if(!(a===t.b||a===t.u))if(!A.cu(a))if(s!==6)r=s===7&&A.d8(a.x)
return r},
cu(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.X},
tU(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
oU(a){return a>0?new Array(a):v.typeUniverse.sEA},
aV:function aV(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
hf:function hf(){this.c=this.b=this.a=null},
et:function et(a){this.a=a},
he:function he(){},
eu:function eu(a){this.a=a},
yZ(a,b){var s,r
if(B.a.F(a,"Digit"))return a.charCodeAt(5)
s=b.charCodeAt(0)
if(b.length<=1)r=!(s>=32&&s<=127)
else r=!0
if(r){r=B.a9.h(0,a)
return r==null?null:r.charCodeAt(0)}if(!(s>=$.va()&&s<=$.vb()))r=s>=$.vh()&&s<=$.vi()
else r=!0
if(r)return b.toLowerCase().charCodeAt(0)
return null},
x8(a){var s=B.a9.ga9(),r=A.y(t.S,t.N)
r.jn(A.ad(s,new A.oH(),s.$ti.i("d.E"),t.a9))
return new A.oG(a,r)},
yw(a){var s,r,q,p,o=a.fp(),n=A.y(t.N,t.S)
for(s=a.a,r=0;r<o;++r){q=a.kG()
p=a.c
a.c=p+1
n.j(0,q,s.charCodeAt(p))}return n},
rb(a){var s,r,q,p,o=A.x8(a),n=o.fp(),m=A.y(t.N,t.g6)
for(s=o.a,r=o.b,q=0;q<n;++q){p=o.c
o.c=p+1
p=r.h(0,s.charCodeAt(p))
p.toString
m.j(0,p,A.yw(o))}return m},
xM(a){if(a==null||a.length>=2)return null
return a.toLowerCase().charCodeAt(0)},
oG:function oG(a,b){this.a=a
this.b=b
this.c=0},
oH:function oH(){},
dC:function dC(a){this.a=a},
wR(){var s,r,q
if(self.scheduleImmediate!=null)return A.yB()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.d7(new A.nL(s),1)).observe(r,{childList:true})
return new A.nK(s,r,q)}else if(self.setImmediate!=null)return A.yC()
return A.yD()},
wS(a){self.scheduleImmediate(A.d7(new A.nM(a),0))},
wT(a){self.setImmediate(A.d7(new A.nN(a),0))},
wU(a){A.qE(B.A,a)},
qE(a,b){var s=B.d.aC(a.a,1000)
return A.x9(s<0?0:s,b)},
x9(a,b){var s=new A.hx()
s.hf(a,b)
return s},
r(a){return new A.e0(new A.F($.A,a.i("F<0>")),a.i("e0<0>"))},
q(a,b){a.$2(0,null)
b.b=!0
return b.a},
k(a,b){A.xG(a,b)},
p(a,b){b.aD(a)},
o(a,b){b.d_(A.N(a),A.aK(a))},
xG(a,b){var s,r,q=new A.p_(b),p=new A.p0(b)
if(a instanceof A.F)a.eD(q,p,t.z)
else{s=t.z
if(a instanceof A.F)a.bw(q,p,s)
else{r=new A.F($.A,t.eI)
r.a=8
r.c=a
r.eD(q,p,s)}}},
t(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(r){e=r
d=c}}}}(a,1)
return $.A.dk(new A.pD(s))},
tG(a,b,c){return 0},
ic(a){var s
if(t.C.b(a)){s=a.gba()
if(s!=null)return s}return B.z},
qk(a,b){var s=a==null?b.a(a):a,r=new A.F($.A,b.i("F<0>"))
r.aK(s)
return r},
qj(a,b,c){var s
if(b==null&&!c.b(null))throw A.b(A.cw(null,"computation","The type parameter is not nullable"))
s=new A.F($.A,c.i("F<0>"))
A.aX(a,new A.lI(b,s,c))
return s},
ql(a,b){var s,r,q,p,o,n,m,l,k,j,i,h={},g=null,f=!1,e=new A.F($.A,b.i("F<v<0>>"))
h.a=null
h.b=0
h.c=h.d=null
s=new A.lK(h,g,f,e)
try{for(n=a.length,m=t.b,l=0,k=0;l<a.length;a.length===n||(0,A.D)(a),++l){r=a[l]
q=k
r.bw(new A.lJ(h,q,e,b,g,f),s,m)
k=++h.b}if(k===0){n=e
n.bH(A.e([],b.i("u<0>")))
return n}h.a=A.bG(k,null,!1,b.i("0?"))}catch(j){p=A.N(j)
o=A.aK(j)
if(h.b===0||f){n=e
m=p
k=o
i=A.qW(m,k)
m=new A.am(m,k==null?A.ic(m):k)
n.bE(m)
return n}else{h.d=p
h.c=o}}return e},
qW(a,b){if($.A===B.j)return null
return null},
y4(a,b){if($.A!==B.j)A.qW(a,b)
if(b==null)if(t.C.b(a)){b=a.gba()
if(b==null){A.tg(a,B.z)
b=B.z}}else b=B.z
else if(t.C.b(a))A.tg(a,b)
return new A.am(a,b)},
wZ(a,b){var s=new A.F($.A,b.i("F<0>"))
s.a=8
s.c=a
return s},
o4(a,b,c){var s,r,q,p={},o=p.a=a
while(s=o.a,(s&4)!==0){o=o.c
p.a=o}if(o===b){s=A.wJ()
b.bE(new A.am(new A.aT(!0,o,null,"Cannot complete a future with itself"),s))
return}r=b.a&1
s=o.a=s|r
if((s&24)===0){q=b.c
b.a=b.a&1|4
b.c=o
o.el(q)
return}if(!c)if(b.c==null)o=(s&16)===0||r!==0
else o=!1
else o=!0
if(o){q=b.bj()
b.bF(p.a)
A.ck(b,q)
return}b.a^=2
A.d3(null,null,b.b,new A.o5(p,b))},
ck(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g={},f=g.a=a
for(;;){s={}
r=f.a
q=(r&16)===0
p=!q
if(b==null){if(p&&(r&1)===0){f=f.c
A.hH(f.a,f.b)}return}s.a=b
o=b.a
for(f=b;o!=null;f=o,o=n){f.a=null
A.ck(g.a,f)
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
if(r){A.hH(m.a,m.b)
return}j=$.A
if(j!==k)$.A=k
else j=null
f=f.c
if((f&15)===8)new A.o9(s,g,p).$0()
else if(q){if((f&1)!==0)new A.o8(s,m).$0()}else if((f&2)!==0)new A.o7(g,s).$0()
if(j!=null)$.A=j
f=s.c
if(f instanceof A.F){r=s.a.$ti
r=r.i("M<2>").b(f)||!r.y[1].b(f)}else r=!1
if(r){i=s.a.b
if((f.a&24)!==0){h=i.c
i.c=null
b=i.bO(h)
i.a=f.a&30|i.a&1
i.c=f.c
g.a=f
continue}else A.o4(f,i,!0)
return}}i=s.a.b
h=i.c
i.c=null
b=i.bO(h)
f=s.b
r=s.c
if(!f){i.a=8
i.c=r}else{i.a=i.a&1|16
i.c=r}g.a=i
f=i}},
ub(a,b){if(t.W.b(a))return b.dk(a)
if(t.bI.b(a))return a
throw A.b(A.cw(a,"onError",u.l))},
yi(){var s,r
for(s=$.d2;s!=null;s=$.d2){$.eH=null
r=s.b
$.d2=r
if(r==null)$.eG=null
s.a.$0()}},
yt(){$.qX=!0
try{A.yi()}finally{$.eH=null
$.qX=!1
if($.d2!=null)$.rf().$1(A.uk())}},
uh(a){var s=new A.h7(a),r=$.eG
if(r==null){$.d2=$.eG=s
if(!$.qX)$.rf().$1(A.uk())}else $.eG=r.b=s},
yp(a){var s,r,q,p=$.d2
if(p==null){A.uh(a)
$.eH=$.eG
return}s=new A.h7(a)
r=$.eH
if(r==null){s.b=p
$.d2=$.eH=s}else{q=r.b
s.b=q
$.eH=r.b=s
if(q==null)$.eG=s}},
uB(a){var s=null,r=$.A
if(B.j===r){A.d3(s,s,B.j,a)
return}A.d3(s,s,r,r.cY(a))},
zL(a){A.eI(a,"stream",t.K)
return new A.hv()},
dU(a,b){var s=null
return a?new A.es(s,s,b.i("es<0>")):new A.e1(s,s,b.i("e1<0>"))},
uf(a){return},
wW(a,b){if(b==null)b=A.yF()
if(t.da.b(b))return a.dk(b)
if(t.d5.b(b))return b
throw A.b(A.ax("handleError callback must take either an Object (the error), or both an Object (the error) and a StackTrace.",null))},
yl(a,b){A.hH(a,b)},
yk(){},
aX(a,b){var s=$.A
if(s===B.j)return A.qE(a,b)
return A.qE(a,s.cY(b))},
hH(a,b){A.yp(new A.pz(a,b))},
uc(a,b,c,d){var s,r=$.A
if(r===c)return d.$0()
$.A=c
s=r
try{r=d.$0()
return r}finally{$.A=s}},
ud(a,b,c,d,e){var s,r=$.A
if(r===c)return d.$1(e)
$.A=c
s=r
try{r=d.$1(e)
return r}finally{$.A=s}},
yo(a,b,c,d,e,f){var s,r=$.A
if(r===c)return d.$2(e,f)
$.A=c
s=r
try{r=d.$2(e,f)
return r}finally{$.A=s}},
d3(a,b,c,d){if(B.j!==c){d=c.cY(d)
d=d}A.uh(d)},
nL:function nL(a){this.a=a},
nK:function nK(a,b,c){this.a=a
this.b=b
this.c=c},
nM:function nM(a){this.a=a},
nN:function nN(a){this.a=a},
hx:function hx(){this.b=null},
oK:function oK(a,b){this.a=a
this.b=b},
e0:function e0(a,b){this.a=a
this.b=!1
this.$ti=b},
p_:function p_(a){this.a=a},
p0:function p0(a){this.a=a},
pD:function pD(a){this.a=a},
d_:function d_(a){var _=this
_.a=a
_.e=_.d=_.c=_.b=null},
bR:function bR(a,b){this.a=a
this.$ti=b},
am:function am(a,b){this.a=a
this.b=b},
Y:function Y(a,b){this.a=a
this.$ti=b},
cU:function cU(a,b,c,d,e,f){var _=this
_.ay=0
_.CW=_.ch=null
_.w=a
_.a=b
_.c=c
_.d=d
_.e=e
_.r=_.f=null
_.$ti=f},
ch:function ch(){},
es:function es(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.r=_.e=_.d=null
_.$ti=c},
oI:function oI(a,b){this.a=a
this.b=b},
oJ:function oJ(a){this.a=a},
e1:function e1(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.r=_.e=_.d=null
_.$ti=c},
lI:function lI(a,b,c){this.a=a
this.b=b
this.c=c},
lK:function lK(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
lJ:function lJ(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
e5:function e5(){},
aA:function aA(a,b){this.a=a
this.$ti=b},
bP:function bP(a,b,c,d,e){var _=this
_.a=null
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
F:function F(a,b){var _=this
_.a=0
_.b=a
_.c=null
_.$ti=b},
o1:function o1(a,b){this.a=a
this.b=b},
o6:function o6(a,b){this.a=a
this.b=b},
o5:function o5(a,b){this.a=a
this.b=b},
o3:function o3(a,b){this.a=a
this.b=b},
o2:function o2(a,b){this.a=a
this.b=b},
o9:function o9(a,b,c){this.a=a
this.b=b
this.c=c},
oa:function oa(a,b){this.a=a
this.b=b},
ob:function ob(a){this.a=a},
o8:function o8(a,b){this.a=a
this.b=b},
o7:function o7(a,b){this.a=a
this.b=b},
h7:function h7(a){this.a=a
this.b=null},
cQ:function cQ(){},
nj:function nj(a,b){this.a=a
this.b=b},
nk:function nk(a,b){this.a=a
this.b=b},
e6:function e6(){},
e7:function e7(){},
by:function by(){},
nV:function nV(a){this.a=a},
eq:function eq(){},
hc:function hc(){},
e8:function e8(a){this.b=a
this.a=null},
nY:function nY(){},
hn:function hn(){this.a=0
this.c=this.b=null},
oo:function oo(a,b){this.a=a
this.b=b},
cW:function cW(a){this.a=1
this.b=a
this.c=null},
hv:function hv(){},
oX:function oX(){},
oA:function oA(){},
oE:function oE(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
oB:function oB(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
oC:function oC(a,b){this.a=a
this.b=b},
oD:function oD(a,b,c){this.a=a
this.b=b
this.c=c},
pz:function pz(a,b){this.a=a
this.b=b},
qH(a,b){var s=a[b]
return s===a?null:s},
qJ(a,b,c){if(c==null)a[b]=a
else a[b]=c},
qI(){var s=Object.create(null)
A.qJ(s,"<non-identifier-key>",s)
delete s["<non-identifier-key>"]
return s},
wb(a,b){return new A.aM(a.i("@<0>").J(b).i("aM<1,2>"))},
ab(a,b,c){return A.ur(a,new A.aM(b.i("@<0>").J(c).i("aM<1,2>")))},
y(a,b){return new A.aM(a.i("@<0>").J(b).i("aM<1,2>"))},
wc(a){return new A.cn(a.i("cn<0>"))},
dz(a){return new A.cn(a.i("cn<0>"))},
qK(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
tz(a,b,c){var s=new A.cX(a,b,c.i("cX<0>"))
s.c=a.e
return s},
qq(a,b,c){var s=A.wb(b,c)
a.H(0,new A.mj(s,b,c))
return s},
wd(a,b){var s,r,q=A.wc(b)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.D)(a),++r)q.A(0,b.a(a[r]))
return q},
qs(a){var s,r
if(A.r7(a))return"{...}"
s=new A.a6("")
try{r={}
$.cs.push(a)
s.a+="{"
r.a=!0
a.H(0,new A.mo(r,s))
s.a+="}"}finally{$.cs.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
dB(a,b){return new A.dA(A.bG(A.we(a),null,!1,b.i("0?")),b.i("dA<0>"))},
we(a){if(a==null||a<8)return 8
else if((a&a-1)>>>0!==0)return A.wf(a)
return a},
wf(a){var s
a=(a<<1>>>0)-1
for(;;a=s){s=(a&a-1)>>>0
if(s===0)return a}},
ec:function ec(){},
of:function of(a){this.a=a},
oe:function oe(a){this.a=a},
ed:function ed(a){var _=this
_.a=0
_.e=_.d=_.c=_.b=null
_.$ti=a},
cl:function cl(a,b){this.a=a
this.$ti=b},
hh:function hh(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
cn:function cn(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
on:function on(a){this.a=a
this.c=this.b=null},
cX:function cX(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
mj:function mj(a,b,c){this.a=a
this.b=b
this.c=c},
E:function E(){},
G:function G(){},
mm:function mm(a){this.a=a},
mn:function mn(a){this.a=a},
mo:function mo(a,b){this.a=a
this.b=b},
ef:function ef(a,b){this.a=a
this.$ti=b},
hm:function hm(a,b,c){var _=this
_.a=a
_.b=b
_.c=null
_.$ti=c},
hy:function hy(){},
dE:function dE(){},
bM:function bM(a,b){this.a=a
this.$ti=b},
dA:function dA(a,b){var _=this
_.a=a
_.d=_.c=_.b=0
_.$ti=b},
hl:function hl(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=null
_.$ti=e},
bp:function bp(){},
eo:function eo(){},
ez:function ez(){},
u9(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.N(r)
q=A.aa(String(s),null,null)
throw A.b(q)}q=A.p6(p)
return q},
p6(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.hj(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.p6(a[s])
return a},
xz(a,b,c){var s,r,q,p,o=c-b
if(o<=4096)s=$.v3()
else s=new Uint8Array(o)
for(r=J.ap(a),q=0;q<o;++q){p=r.h(a,b+q)
if((p&255)!==p)p=255
s[q]=p}return s},
xy(a,b,c,d){var s=a?$.v2():$.v1()
if(s==null)return null
if(0===c&&d===b.length)return A.tS(s,b)
return A.tS(s,b.subarray(c,d))},
tS(a,b){var s,r
try{s=a.decode(b)
return s}catch(r){}return null},
rB(a,b,c,d,e,f){if(B.d.ah(f,4)!==0)throw A.b(A.aa("Invalid base64 padding, padded length must be multiple of four, is "+f,a,c))
if(d+e!==f)throw A.b(A.aa("Invalid base64 padding, '=' not at the end",a,b))
if(e>2)throw A.b(A.aa("Invalid base64 padding, more than two '=' characters",a,b))},
wV(a,b,c,d,e,f,g,h){var s,r,q,p,o,n,m=h>>>2,l=3-(h&3)
for(s=f.$flags|0,r=c,q=0;r<d;++r){p=b[r]
q=(q|p)>>>0
m=(m<<8|p)&16777215;--l
if(l===0){o=g+1
s&2&&A.Z(f)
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
if(3-l===1){s&2&&A.Z(f)
f[g]=a.charCodeAt(m>>>2&63)
f[o]=a.charCodeAt(m<<4&63)
f[n]=61
f[n+1]=61}else{s&2&&A.Z(f)
f[g]=a.charCodeAt(m>>>10&63)
f[o]=a.charCodeAt(m>>>4&63)
f[n]=a.charCodeAt(m<<2&63)
f[n+1]=61}return 0}return(m<<2|3-l)>>>0}for(r=c;r<d;){p=b[r]
if(p<0||p>255)break;++r}throw A.b(A.cw(b,"Not a byte value at index "+r+": 0x"+B.d.cd(b[r],16),null))},
t_(a,b,c){return new A.dv(a,b)},
xR(a){return a.l1()},
x_(a,b){return new A.ok(a,[],A.yL())},
x0(a,b,c){var s,r=new A.a6("")
A.ty(a,r,b,c)
s=r.a
return s.charCodeAt(0)==0?s:s},
ty(a,b,c,d){var s=A.x_(b,c)
s.cg(a)},
tT(a){switch(a){case 65:return"Missing extension byte"
case 67:return"Unexpected extension byte"
case 69:return"Invalid UTF-8 byte"
case 71:return"Overlong encoding"
case 73:return"Out of unicode range"
case 75:return"Encoded surrogate"
case 77:return"Unfinished UTF-8 octet sequence"
default:return""}},
hj:function hj(a,b){this.a=a
this.b=b
this.c=null},
oj:function oj(a){this.a=a},
oi:function oi(a){this.a=a},
hk:function hk(a){this.a=a},
ee:function ee(a,b,c){this.b=a
this.c=b
this.a=c},
oS:function oS(){},
oR:function oR(){},
ig:function ig(){},
ih:function ih(){},
nO:function nO(a){this.a=0
this.b=a},
nP:function nP(){},
oQ:function oQ(a,b){this.a=a
this.b=b},
ij:function ij(){},
nW:function nW(a){this.a=a},
eU:function eU(){},
hs:function hs(a,b,c){this.a=a
this.b=b
this.$ti=c},
eX:function eX(){},
df:function df(){},
hg:function hg(a,b){this.a=a
this.b=b},
jb:function jb(){},
dv:function dv(a,b){this.a=a
this.b=b},
fs:function fs(a,b){this.a=a
this.b=b},
lZ:function lZ(){},
m0:function m0(a){this.b=a},
oh:function oh(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=!1},
m_:function m_(a){this.a=a},
ol:function ol(){},
om:function om(a,b){this.a=a
this.b=b},
ok:function ok(a,b,c){this.c=a
this.a=b
this.b=c},
fU:function fU(){},
nX:function nX(a,b){this.a=a
this.b=b},
oF:function oF(a,b){this.a=a
this.b=b},
er:function er(){},
hB:function hB(a,b,c){this.a=a
this.b=b
this.c=c},
nB:function nB(){},
nD:function nD(){},
hA:function hA(a){this.b=this.a=0
this.c=a},
oT:function oT(a,b){var _=this
_.d=a
_.b=_.a=0
_.c=b},
nC:function nC(a){this.a=a},
eD:function eD(a){this.a=a
this.b=16
this.c=0},
hD:function hD(){},
r6(a){var s=A.cf(a,null)
if(s!=null)return s
throw A.b(A.aa(a,null,null))},
vS(a,b){a=A.a2(a,new Error())
a.stack=b.l(0)
throw a},
bG(a,b,c,d){var s,r=c?J.rV(a,d):J.rU(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
wg(a,b,c){var s,r=A.e([],c.i("u<0>"))
for(s=J.T(a);s.m();)r.push(s.gn())
r.$flags=1
return r},
P(a,b){var s,r
if(Array.isArray(a))return A.e(a.slice(0),b.i("u<0>"))
s=A.e([],b.i("u<0>"))
for(r=J.T(a);r.m();)s.push(r.gn())
return s},
qr(a,b){var s=A.wg(a,!1,b)
s.$flags=3
return s},
tl(a,b,c){var s,r,q,p,o
A.aN(b,"start")
s=c==null
r=!s
if(r){q=c-b
if(q<0)throw A.b(A.ae(c,b,null,"end",null))
if(q===0)return""}if(Array.isArray(a)){p=a
o=p.length
if(s)c=o
return A.tf(b>0||c<o?p.slice(b,c):p)}if(t.bm.b(a))return A.wL(a,b,c)
if(r)a=J.vv(a,c)
if(b>0)a=J.hQ(a,b)
s=A.P(a,t.S)
return A.tf(s)},
wK(a){return A.as(a)},
wL(a,b,c){var s=a.length
if(b>=s)return""
return A.wA(a,b,c==null||c>s?s:c)},
X(a,b){return new A.lV(a,A.rZ(a,!1,b,!1,!1,""))},
tk(a,b,c){var s=J.T(b)
if(!s.m())return a
if(c.length===0){do a+=A.a(s.gn())
while(s.m())}else{a+=A.a(s.gn())
while(s.m())a=a+c+A.a(s.gn())}return a},
qF(){var s,r,q=A.wx()
if(q==null)throw A.b(A.V("'Uri.base' is not supported"))
s=$.tu
if(s!=null&&q===$.tt)return s
r=A.qG(q)
$.tu=r
$.tt=q
return r},
eC(a,b,c,d){var s,r,q,p,o,n="0123456789ABCDEF"
if(c===B.k){s=$.v_()
s=s.b.test(b)}else s=!1
if(s)return b
r=B.F.b3(b)
for(s=r.length,q=0,p="";q<s;++q){o=r[q]
if(o<128&&(u.S.charCodeAt(o)&a)!==0)p+=A.as(o)
else p=d&&o===32?p+"+":p+"%"+n[o>>>4&15]+n[o&15]}return p.charCodeAt(0)==0?p:p},
xq(a){var s,r,q
if(!$.v0())return A.xr(a)
s=new URLSearchParams()
a.H(0,new A.oO(s))
r=s.toString()
q=r.length
if(q>0&&r[q-1]==="=")r=B.a.p(r,0,q-1)
return r.replace(/=&|\*|%7E/g,b=>b==="=&"?"&":b==="*"?"%2A":"~")},
wJ(){return A.aK(new Error())},
f1(a,b,c){var s="microsecond"
if(b<0||b>999)throw A.b(A.ae(b,0,999,s,null))
if(a<-864e13||a>864e13)throw A.b(A.ae(a,-864e13,864e13,"millisecondsSinceEpoch",null))
if(a===864e13&&b!==0)throw A.b(A.cw(b,s,"Time including microseconds is outside valid range"))
A.eI(c,"isUtc",t.y)
return a},
rI(a){var s=Math.abs(a),r=a<0?"-":""
if(s>=1000)return""+a
if(s>=100)return r+"0"+s
if(s>=10)return r+"00"+s
return r+"000"+s},
vJ(a){var s=Math.abs(a),r=a<0?"-":"+"
if(s>=1e5)return r+s
return r+"0"+s},
iH(a){if(a>=100)return""+a
if(a>=10)return"0"+a
return"00"+a},
bi(a){if(a>=10)return""+a
return"0"+a},
ja(a,b){return new A.aE(a+1000*b)},
vR(a,b){var s,r
for(s=0;s<4;++s){r=a[s]
if(r.b===b)return r}throw A.b(A.cw(b,"name","No enum value with that name"))},
fc(a){if(typeof a=="number"||A.pn(a)||a==null)return J.b2(a)
if(typeof a=="string")return JSON.stringify(a)
return A.te(a)},
vT(a,b){A.eI(a,"error",t.K)
A.eI(b,"stackTrace",t.gm)
A.vS(a,b)},
bX(a){return new A.eO(a)},
ax(a,b){return new A.aT(!1,null,b,a)},
cw(a,b,c){return new A.aT(!0,a,b,c)},
ia(a,b){return a},
fO(a,b){return new A.dQ(null,null,!0,a,b,"Value not in range")},
ae(a,b,c,d,e){return new A.dQ(b,c,!0,a,d,"Invalid value")},
wB(a,b,c,d){if(a<b||a>c)throw A.b(A.ae(a,b,c,d,null))
return a},
bo(a,b,c){if(0>a||a>c)throw A.b(A.ae(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.b(A.ae(b,a,c,"end",null))
return b}return c},
aN(a,b){if(a<0)throw A.b(A.ae(a,0,null,b,null))
return a},
fn(a,b,c,d,e){return new A.fm(b,!0,a,e,"Index out of range")},
V(a){return new A.dZ(a)},
tr(a){return new A.fW(a)},
b7(a){return new A.bs(a)},
a4(a){return new A.f0(a)},
ag(a){return new A.bO(a)},
aa(a,b,c){return new A.bj(a,b,c)},
w3(a,b,c){var s,r
if(A.r7(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.e([],t.s)
$.cs.push(a)
try{A.yh(a,s)}finally{$.cs.pop()}r=A.tk(b,s,", ")+c
return r.charCodeAt(0)==0?r:r},
fo(a,b,c){var s,r
if(A.r7(a))return b+"..."+c
s=new A.a6(b)
$.cs.push(a)
try{r=s
r.a=A.tk(r.a,a,", ")}finally{$.cs.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
yh(a,b){var s,r,q,p,o,n,m,l=a.gu(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.m())return
s=A.a(l.gn())
b.push(s)
k+=s.length+2;++j}if(!l.m()){if(j<=5)return
r=b.pop()
q=b.pop()}else{p=l.gn();++j
if(!l.m()){if(j<=4){b.push(A.a(p))
return}r=A.a(p)
q=b.pop()
k+=r.length+2}else{o=l.gn();++j
for(;l.m();p=o,o=n){n=l.gn();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
k-=b.pop().length+2;--j}b.push("...")
return}}q=A.a(p)
r=A.a(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)b.push(m)
b.push(q)
b.push(r)},
t3(a,b,c,d,e){return new A.bg(a,b.i("@<0>").J(c).J(d).J(e).i("bg<1,2,3,4>"))},
bI(a,b,c,d){var s
if(B.i===c){s=J.aC(a)
b=J.aC(b)
return A.nm(A.bt(A.bt($.hM(),s),b))}if(B.i===d){s=J.aC(a)
b=J.aC(b)
c=J.aC(c)
return A.nm(A.bt(A.bt(A.bt($.hM(),s),b),c))}s=J.aC(a)
b=J.aC(b)
c=J.aC(c)
d=J.aC(d)
d=A.nm(A.bt(A.bt(A.bt(A.bt($.hM(),s),b),c),d))
return d},
wn(a){var s,r,q=$.hM()
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.D)(a),++r)q=A.bt(q,J.aC(a[r]))
return A.nm(q)},
q4(a){A.zb(a)},
qG(a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=null,a4=a5.length
if(a4>=5){s=((a5.charCodeAt(4)^58)*3|a5.charCodeAt(0)^100|a5.charCodeAt(1)^97|a5.charCodeAt(2)^116|a5.charCodeAt(3)^97)>>>0
if(s===0)return A.ts(a4<a4?B.a.p(a5,0,a4):a5,5,a3).gfD()
else if(s===32)return A.ts(B.a.p(a5,5,a4),0,a3).gfD()}r=A.bG(8,0,!1,t.S)
r[0]=0
r[1]=-1
r[2]=-1
r[7]=-1
r[3]=0
r[4]=0
r[5]=a4
r[6]=a4
if(A.ug(a5,0,a4,0,r)>=14)r[7]=a4
q=r[1]
if(q>=0)if(A.ug(a5,0,q,20,r)===20)r[7]=q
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
if(!(i&&o+1===n)){if(!B.a.W(a5,"\\",n))if(p>0)h=B.a.W(a5,"\\",p-1)||B.a.W(a5,"\\",p-2)
else h=!1
else h=!0
if(!h){if(!(m<a4&&m===n+2&&B.a.W(a5,"..",n)))h=m>n+2&&B.a.W(a5,"/..",m-3)
else h=!0
if(!h)if(q===4){if(B.a.W(a5,"file",0)){if(p<=0){if(!B.a.W(a5,"/",n)){g="file:///"
s=3}else{g="file://"
s=2}a5=g+B.a.p(a5,n,a4)
m+=s
l+=s
a4=a5.length
p=7
o=7
n=7}else if(n===m){++l
f=m+1
a5=B.a.b9(a5,n,m,"/");++a4
m=f}j="file"}else if(B.a.W(a5,"http",0)){if(i&&o+3===n&&B.a.W(a5,"80",o+1)){l-=3
e=n-3
m-=3
a5=B.a.b9(a5,o,n,"")
a4-=3
n=e}j="http"}}else if(q===5&&B.a.W(a5,"https",0)){if(i&&o+4===n&&B.a.W(a5,"443",o+1)){l-=4
e=n-4
m-=4
a5=B.a.b9(a5,o,n,"")
a4-=3
n=e}j="https"}k=!h}}}}if(k)return new A.ht(a4<a5.length?B.a.p(a5,0,a4):a5,q,p,o,n,m,l,j)
if(j==null)if(q>0)j=A.xs(a5,0,q)
else{if(q===0)A.d0(a5,0,"Invalid empty scheme")
j=""}d=a3
if(p>0){c=q+3
b=c<p?A.xt(a5,c,p-1):""
a=A.xn(a5,p,o,!1)
i=o+1
if(i<n){a0=A.cf(B.a.p(a5,i,n),a3)
d=A.xp(a0==null?A.av(A.aa("Invalid port",a5,i)):a0,j)}}else{a=a3
b=""}a1=A.xo(a5,n,m,a3,j,a!=null)
a2=m<l?A.qQ(a5,m+1,l,a3):a3
return A.qO(j,b,a,d,a1,a2,l<a4?A.xm(a5,l+1,a4):a3)},
wQ(a){return A.oP(a,0,a.length,B.k,!1)},
tw(a){var s=t.N
return B.b.f3(A.e(a.split("&"),t.s),A.y(s,s),new A.nA(B.k))},
h_(a,b,c){throw A.b(A.aa("Illegal IPv4 address, "+a,b,c))},
wN(a,b,c,d,e){var s,r,q,p,o,n,m,l,k="invalid character"
for(s=d.$flags|0,r=b,q=r,p=0,o=0;;){n=q>=c?0:a.charCodeAt(q)
m=n^48
if(m<=9){if(o!==0||q===r){o=o*10+m
if(o<=255){++q
continue}A.h_("each part must be in the range 0..255",a,r)}A.h_("parts must not have leading zeros",a,r)}if(q===r){if(q===c)break
A.h_(k,a,q)}l=p+1
s&2&&A.Z(d)
d[e+p]=o
if(n===46){if(l<4){++q
p=l
r=q
o=0
continue}break}if(q===c){if(l===4)return
break}A.h_(k,a,q)
p=l}A.h_("IPv4 address should contain exactly 4 parts",a,q)},
wO(a,b,c){var s
if(b===c)throw A.b(A.aa("Empty IP address",a,b))
if(a.charCodeAt(b)===118){s=A.wP(a,b,c)
if(s!=null)throw A.b(s)
return!1}A.tv(a,b,c)
return!0},
wP(a,b,c){var s,r,q,p,o="Missing hex-digit in IPvFuture address";++b
for(s=b;;s=r){if(s<c){r=s+1
q=a.charCodeAt(s)
if((q^48)<=9)continue
p=q|32
if(p>=97&&p<=102)continue
if(q===46){if(r-1===b)return new A.bj(o,a,r)
s=r
break}return new A.bj("Unexpected character",a,r-1)}if(s-1===b)return new A.bj(o,a,s)
return new A.bj("Missing '.' in IPvFuture address",a,s)}if(s===c)return new A.bj("Missing address in IPvFuture address, host, cursor",null,null)
for(;;){if((u.S.charCodeAt(a.charCodeAt(s))&16)!==0){++s
if(s<c)continue
return null}return new A.bj("Invalid IPvFuture address character",a,s)}},
tv(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a="an address must contain at most 8 parts",a0=new A.nz(a1)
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
continue}a0.$2("an IPv6 part can contain a maximum of 4 hex digits",o)}if(p>o){if(l===46){if(m){if(q<=6){A.wN(a1,o,a3,s,q*2)
q+=2
p=a3
break}a0.$2(a,o)}break}g=q*2
s[g]=B.d.bP(n,8)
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
B.m.aU(s,b,16,s,c)
B.m.k7(s,c,b,0)}}return s},
qO(a,b,c,d,e,f,g){return new A.eA(a,b,c,d,e,f,g)},
tM(a){if(a==="http")return 80
if(a==="https")return 443
return 0},
d0(a,b,c){throw A.b(A.aa(c,a,b))},
xp(a,b){if(a!=null&&a===A.tM(b))return null
return a},
xn(a,b,c,d){var s,r,q,p,o,n,m,l
if(b===c)return""
if(a.charCodeAt(b)===91){s=c-1
if(a.charCodeAt(s)!==93)A.d0(a,b,"Missing end `]` to match `[` in host")
r=b+1
q=""
if(a.charCodeAt(r)!==118){p=A.xk(a,r,s)
if(p<s){o=p+1
q=A.tR(a,B.a.W(a,"25",o)?p+3:o,s,"%25")}s=p}n=A.wO(a,r,s)
m=B.a.p(a,r,s)
return"["+(n?m.toLowerCase():m)+q+"]"}for(l=b;l<c;++l)if(a.charCodeAt(l)===58){s=B.a.c0(a,"%",b)
s=s>=b&&s<c?s:c
if(s<c){o=s+1
q=A.tR(a,B.a.W(a,"25",o)?s+3:o,c,"%25")}else q=""
A.tv(a,b,s)
return"["+B.a.p(a,b,s)+q+"]"}return A.xv(a,b,c)},
xk(a,b,c){var s=B.a.c0(a,"%",b)
return s>=b&&s<c?s:c},
tR(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=d!==""?new A.a6(d):null
for(s=b,r=s,q=!0;s<c;){p=a.charCodeAt(s)
if(p===37){o=A.qR(a,s,!0)
n=o==null
if(n&&q){s+=3
continue}if(i==null)i=new A.a6("")
m=i.a+=B.a.p(a,r,s)
if(n)o=B.a.p(a,s,s+3)
else if(o==="%")A.d0(a,s,"ZoneID should not contain % anymore")
i.a=m+o
s+=3
r=s
q=!0}else if(p<127&&(u.S.charCodeAt(p)&1)!==0){if(q&&65<=p&&90>=p){if(i==null)i=new A.a6("")
if(r<s){i.a+=B.a.p(a,r,s)
r=s}q=!1}++s}else{l=1
if((p&64512)===55296&&s+1<c){k=a.charCodeAt(s+1)
if((k&64512)===56320){p=65536+((p&1023)<<10)+(k&1023)
l=2}}j=B.a.p(a,r,s)
if(i==null){i=new A.a6("")
n=i}else n=i
n.a+=j
m=A.qP(p)
n.a+=m
s+=l
r=s}}if(i==null)return B.a.p(a,b,c)
if(r<c){j=B.a.p(a,r,c)
i.a+=j}n=i.a
return n.charCodeAt(0)==0?n:n},
xv(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=u.S
for(s=b,r=s,q=null,p=!0;s<c;){o=a.charCodeAt(s)
if(o===37){n=A.qR(a,s,!0)
m=n==null
if(m&&p){s+=3
continue}if(q==null)q=new A.a6("")
l=B.a.p(a,r,s)
if(!p)l=l.toLowerCase()
k=q.a+=l
j=3
if(m)n=B.a.p(a,s,s+3)
else if(n==="%"){n="%25"
j=1}q.a=k+n
s+=j
r=s
p=!0}else if(o<127&&(h.charCodeAt(o)&32)!==0){if(p&&65<=o&&90>=o){if(q==null)q=new A.a6("")
if(r<s){q.a+=B.a.p(a,r,s)
r=s}p=!1}++s}else if(o<=93&&(h.charCodeAt(o)&1024)!==0)A.d0(a,s,"Invalid character")
else{j=1
if((o&64512)===55296&&s+1<c){i=a.charCodeAt(s+1)
if((i&64512)===56320){o=65536+((o&1023)<<10)+(i&1023)
j=2}}l=B.a.p(a,r,s)
if(!p)l=l.toLowerCase()
if(q==null){q=new A.a6("")
m=q}else m=q
m.a+=l
k=A.qP(o)
m.a+=k
s+=j
r=s}}if(q==null)return B.a.p(a,b,c)
if(r<c){l=B.a.p(a,r,c)
if(!p)l=l.toLowerCase()
q.a+=l}m=q.a
return m.charCodeAt(0)==0?m:m},
xs(a,b,c){var s,r,q
if(b===c)return""
if(!A.tO(a.charCodeAt(b)))A.d0(a,b,"Scheme not starting with alphabetic character")
for(s=b,r=!1;s<c;++s){q=a.charCodeAt(s)
if(!(q<128&&(u.S.charCodeAt(q)&8)!==0))A.d0(a,s,"Illegal scheme character")
if(65<=q&&q<=90)r=!0}a=B.a.p(a,b,c)
return A.xj(r?a.toLowerCase():a)},
xj(a){if(a==="http")return"http"
if(a==="file")return"file"
if(a==="https")return"https"
if(a==="package")return"package"
return a},
xt(a,b,c){return A.eB(a,b,c,16,!1,!1)},
xo(a,b,c,d,e,f){var s,r=e==="file",q=r||f
if(a==null)return r?"/":""
else s=A.eB(a,b,c,128,!0,!0)
if(s.length===0){if(r)return"/"}else if(q&&!B.a.F(s,"/"))s="/"+s
return A.xu(s,e,f)},
xu(a,b,c){var s=b.length===0
if(s&&!c&&!B.a.F(a,"/")&&!B.a.F(a,"\\"))return A.xw(a,!s||c)
return A.xx(a)},
qQ(a,b,c,d){if(a!=null){if(d!=null)throw A.b(A.ax("Both query and queryParameters specified",null))
return A.eB(a,b,c,256,!0,!1)}if(d==null)return null
return A.xq(d)},
xr(a){var s={},r=new A.a6("")
s.a=""
a.H(0,new A.oM(new A.oN(s,r)))
s=r.a
return s.charCodeAt(0)==0?s:s},
xm(a,b,c){return A.eB(a,b,c,256,!0,!1)},
qR(a,b,c){var s,r,q,p,o,n=b+2
if(n>=a.length)return"%"
s=a.charCodeAt(b+1)
r=a.charCodeAt(n)
q=A.pQ(s)
p=A.pQ(r)
if(q<0||p<0)return"%"
o=q*16+p
if(o<127&&(u.S.charCodeAt(o)&1)!==0)return A.as(c&&65<=o&&90>=o?(o|32)>>>0:o)
if(s>=97||r>=97)return B.a.p(a,b,b+3).toUpperCase()
return null},
qP(a){var s,r,q,p,o,n="0123456789ABCDEF"
if(a<=127){s=new Uint8Array(3)
s[0]=37
s[1]=n.charCodeAt(a>>>4)
s[2]=n.charCodeAt(a&15)}else{if(a>2047)if(a>65535){r=240
q=4}else{r=224
q=3}else{r=192
q=2}s=new Uint8Array(3*q)
for(p=0;--q,q>=0;r=128){o=B.d.j3(a,6*q)&63|r
s[p]=37
s[p+1]=n.charCodeAt(o>>>4)
s[p+2]=n.charCodeAt(o&15)
p+=3}}return A.tl(s,0,null)},
eB(a,b,c,d,e,f){var s=A.tQ(a,b,c,d,e,f)
return s==null?B.a.p(a,b,c):s},
tQ(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=null,i=u.S
for(s=!e,r=b,q=r,p=j;r<c;){o=a.charCodeAt(r)
if(o<127&&(i.charCodeAt(o)&d)!==0)++r
else{n=1
if(o===37){m=A.qR(a,r,!1)
if(m==null){r+=3
continue}if("%"===m)m="%25"
else n=3}else if(o===92&&f)m="/"
else if(s&&o<=93&&(i.charCodeAt(o)&1024)!==0){A.d0(a,r,"Invalid character")
n=j
m=n}else{if((o&64512)===55296){l=r+1
if(l<c){k=a.charCodeAt(l)
if((k&64512)===56320){o=65536+((o&1023)<<10)+(k&1023)
n=2}}}m=A.qP(o)}if(p==null){p=new A.a6("")
l=p}else l=p
l.a=(l.a+=B.a.p(a,q,r))+m
r+=n
q=r}}if(p==null)return j
if(q<c){s=B.a.p(a,q,c)
p.a+=s}s=p.a
return s.charCodeAt(0)==0?s:s},
tP(a){if(B.a.F(a,"."))return!0
return B.a.bq(a,"/.")!==-1},
xx(a){var s,r,q,p,o,n
if(!A.tP(a))return a
s=A.e([],t.s)
for(r=a.split("/"),q=r.length,p=!1,o=0;o<q;++o){n=r[o]
if(n===".."){if(s.length!==0){s.pop()
if(s.length===0)s.push("")}p=!0}else{p="."===n
if(!p)s.push(n)}}if(p)s.push("")
return B.b.aG(s,"/")},
xw(a,b){var s,r,q,p,o,n
if(!A.tP(a))return!b?A.tN(a):a
s=A.e([],t.s)
for(r=a.split("/"),q=r.length,p=!1,o=0;o<q;++o){n=r[o]
if(".."===n){if(s.length!==0&&B.b.gaH(s)!=="..")s.pop()
else s.push("..")
p=!0}else{p="."===n
if(!p)s.push(n.length===0&&s.length===0?"./":n)}}if(s.length===0)return"./"
if(p)s.push("")
if(!b)s[0]=A.tN(s[0])
return B.b.aG(s,"/")},
tN(a){var s,r,q=a.length
if(q>=2&&A.tO(a.charCodeAt(0)))for(s=1;s<q;++s){r=a.charCodeAt(s)
if(r===58)return B.a.p(a,0,s)+"%3A"+B.a.ai(a,s+1)
if(r>127||(u.S.charCodeAt(r)&8)===0)break}return a},
xl(a,b){var s,r,q
for(s=0,r=0;r<2;++r){q=a.charCodeAt(b+r)
if(48<=q&&q<=57)s=s*16+q-48
else{q|=32
if(97<=q&&q<=102)s=s*16+q-87
else throw A.b(A.ax("Invalid URL encoding",null))}}return s},
oP(a,b,c,d,e){var s,r,q,p,o=b
for(;;){if(!(o<c)){s=!0
break}r=a.charCodeAt(o)
q=!0
if(r<=127)if(r!==37)q=e&&r===43
if(q){s=!1
break}++o}if(s)if(B.k===d)return B.a.p(a,b,c)
else p=new A.cA(B.a.p(a,b,c))
else{p=A.e([],t.t)
for(q=a.length,o=b;o<c;++o){r=a.charCodeAt(o)
if(r>127)throw A.b(A.ax("Illegal percent encoding in URI",null))
if(r===37){if(o+3>q)throw A.b(A.ax("Truncated URI",null))
p.push(A.xl(a,o+1))
o+=2}else if(e&&r===43)p.push(32)
else p.push(r)}}return d.aP(p)},
tO(a){var s=a|32
return 97<=s&&s<=122},
ts(a,b,c){var s,r,q,p,o,n,m,l,k="Invalid MIME type",j=A.e([b-1],t.t)
for(s=a.length,r=b,q=-1,p=null;r<s;++r){p=a.charCodeAt(r)
if(p===44||p===59)break
if(p===47){if(q<0){q=r
continue}throw A.b(A.aa(k,a,r))}}if(q<0&&r>b)throw A.b(A.aa(k,a,r))
while(p!==44){j.push(r);++r
for(o=-1;r<s;++r){p=a.charCodeAt(r)
if(p===61){if(o<0)o=r}else if(p===59||p===44)break}if(o>=0)j.push(o)
else{n=B.b.gaH(j)
if(p!==44||r!==n+7||!B.a.W(a,"base64",n+1))throw A.b(A.aa("Expecting '='",a,r))
break}}j.push(r)
m=r+1
if((j.length&1)===1)a=B.as.ks(a,m,s)
else{l=A.tQ(a,m,s,256,!0,!1)
if(l!=null)a=B.a.b9(a,m,s,l)}return new A.ny(a,j,c)},
ug(a,b,c,d,e){var s,r,q
for(s=b;s<c;++s){r=a.charCodeAt(s)^96
if(r>95)r=31
q='\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe3\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x0e\x03\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xea\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\n\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xeb\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\xeb\xeb\xeb\x8b\xeb\xeb\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\xeb\x83\xeb\xeb\x8b\xeb\x8b\xeb\xcd\x8b\xeb\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x92\x83\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\x8b\xeb\x8b\xeb\x8b\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xebD\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x12D\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\xe5\xe5\xe5\x05\xe5D\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe8\x8a\xe5\xe5\x05\xe5\x05\xe5\xcd\x05\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x8a\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05f\x05\xe5\x05\xe5\xac\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05\xe5\xe5\xe5\x05\xe5D\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\xe5\x8a\xe5\xe5\x05\xe5\x05\xe5\xcd\x05\xe5\x05\x05\x05\x05\x05\x05\x05\x05\x05\x8a\x05\x05\x05\x05\x05\x05\x05\x05\x05\x05f\x05\xe5\x05\xe5\xac\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7D\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\xe7\xe7\xe7\xe7\xe7\xe7\xcd\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\xe7\x07\x07\x07\x07\x07\x07\x07\x07\x07\xe7\xe7\xe7\xe7\xe7\xac\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7D\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\xe7\xe7\xe7\xe7\xe7\xe7\xcd\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\xe7\x8a\x07\x07\x07\x07\x07\x07\x07\x07\x07\x07\xe7\xe7\xe7\xe7\xe7\xac\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\x05\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x10\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x12\n\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\v\n\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xec\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\xec\xec\xec\f\xec\xec\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\f\xec\xec\xec\xec\f\xec\f\xec\xcd\f\xec\f\f\f\f\f\f\f\f\f\xec\f\f\f\f\f\f\f\f\f\f\xec\f\xec\f\xec\f\xed\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\xed\xed\xed\r\xed\xed\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\xed\xed\xed\xed\r\xed\r\xed\xed\r\xed\r\r\r\r\r\r\r\r\r\xed\r\r\r\r\r\r\r\r\r\r\xed\r\xed\r\xed\r\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xea\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x0f\xea\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe1\xe1\x01\xe1\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01\xe1\xe9\xe1\xe1\x01\xe1\x01\xe1\xcd\x01\xe1\x01\x01\x01\x01\x01\x01\x01\x01\x01\t\x01\x01\x01\x01\x01\x01\x01\x01\x01\x01"\x01\xe1\x01\xe1\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x11\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xe9\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\v\t\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\x13\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xeb\xeb\v\xeb\xeb\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\v\xeb\xea\xeb\xeb\v\xeb\v\xeb\xcd\v\xeb\v\v\v\v\v\v\v\v\v\xea\v\v\v\v\v\v\v\v\v\v\xeb\v\xeb\v\xeb\xac\xf5\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\xf5\x15\xf5\x15\x15\xf5\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\xf5\xf5\xf5\xf5\xf5\xf5'.charCodeAt(d*96+r)
d=q&31
e[q>>>5]=s}return d},
oO:function oO(a){this.a=a},
aD:function aD(a,b,c){this.a=a
this.b=b
this.c=c},
aE:function aE(a){this.a=a},
o_:function o_(){},
K:function K(){},
eO:function eO(a){this.a=a},
bu:function bu(){},
aT:function aT(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
dQ:function dQ(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
fm:function fm(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
dZ:function dZ(a){this.a=a},
fW:function fW(a){this.a=a},
bs:function bs(a){this.a=a},
f0:function f0(a){this.a=a},
fJ:function fJ(){},
dT:function dT(){},
bO:function bO(a){this.a=a},
bj:function bj(a,b,c){this.a=a
this.b=b
this.c=c},
d:function d(){},
U:function U(a,b,c){this.a=a
this.b=b
this.$ti=c},
I:function I(){},
n:function n(){},
hw:function hw(){},
a6:function a6(a){this.a=a},
nA:function nA(a){this.a=a},
nz:function nz(a){this.a=a},
eA:function eA(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.z=_.y=_.x=_.w=$},
oN:function oN(a,b){this.a=a
this.b=b},
oM:function oM(a){this.a=a},
ny:function ny(a,b,c){this.a=a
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
ha:function ha(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.z=_.y=_.x=_.w=$},
bK:function bK(){},
aq(a,b){var s,r,q,p,o
if(b.length===0)return!1
s=b.split(".")
r=v.G
for(q=s.length,p=0;p<q;++p,r=o){o=r[s[p]]
A.tX(o)
if(o==null)return!1}return a instanceof t.L.a(r)},
my:function my(a){this.a=a},
a0(a){var s
if(typeof a=="function")throw A.b(A.ax("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d){return b(c,d,arguments.length)}}(A.tY,a)
s[$.eL()]=a
return s},
qU(a){var s
if(typeof a=="function")throw A.b(A.ax("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d,e){return b(c,d,e,arguments.length)}}(A.xJ,a)
s[$.eL()]=a
return s},
xI(a){return a.$0()},
tY(a,b,c){if(c>=1)return a.$1(b)
return a.$0()},
xJ(a,b,c,d){if(d>=2)return a.$2(b,c)
if(d===1)return a.$1(b)
return a.$0()},
u8(a){return a==null||A.pn(a)||typeof a=="number"||typeof a=="string"||t.gj.b(a)||t.gc.b(a)||t.go.b(a)||t.dQ.b(a)||t.h7.b(a)||t.an.b(a)||t.bv.b(a)||t.h4.b(a)||t.gN.b(a)||t.A.b(a)||t.ei.b(a)},
a7(a){if(A.u8(a))return a
return new A.pY(new A.ed(t.hg)).$1(a)},
bb(a,b){return a[b]},
um(a,b,c){return a[b].apply(a,c)},
xK(a,b,c,d){return a[b](c,d)},
yG(a,b){var s,r
if(b==null)return new a()
if(b instanceof Array)switch(b.length){case 0:return new a()
case 1:return new a(b[0])
case 2:return new a(b[0],b[1])
case 3:return new a(b[0],b[1],b[2])
case 4:return new a(b[0],b[1],b[2],b[3])}s=[null]
B.b.P(s,b)
r=a.bind.apply(a,s)
String(r)
return new r()},
bV(a,b){var s=new A.F($.A,b.i("F<0>")),r=new A.aA(s,b.i("aA<0>"))
a.then(A.d7(new A.q5(r),1),A.d7(new A.q6(r),1))
return s},
pY:function pY(a){this.a=a},
q5:function q5(a){this.a=a},
q6:function q6(a){this.a=a},
f9:function f9(){},
wH(a,b){return new A.bq(a,b)},
t5(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1){return new A.ce(b1,l,m)},
hu:function hu(a,b,c){this.a=a
this.b=b
this.c=c},
ci:function ci(a,b){this.a=a
this.c=b},
it:function it(a){this.a=a},
iu:function iu(){},
fE:function fE(){},
cL:function cL(a,b){this.a=a
this.b=b},
bq:function bq(a,b){this.a=a
this.b=b},
dw:function dw(a,b){this.a=a
this.b=b},
m2:function m2(a,b){this.a=a
this.b=b},
az:function az(a,b,c,d,e){var _=this
_.b=a
_.d=b
_.e=c
_.f=d
_.r=e},
m1:function m1(){},
mV:function mV(){},
be:function be(a,b){this.a=a
this.b=b},
cH:function cH(a,b,c){this.a=a
this.b=b
this.c=c},
cS:function cS(a,b,c){this.a=a
this.b=b
this.c=c},
h1:function h1(a,b){this.a=a
this.b=b},
e_:function e_(a,b){this.a=a
this.b=b},
bn:function bn(a,b){this.a=a
this.b=b},
bJ:function bJ(a,b){this.a=a
this.b=b},
dP:function dP(a,b){this.a=a
this.b=b},
ce:function ce(a,b,c){this.a=a
this.x=b
this.y=c},
cO:function cO(){},
j4:function j4(){},
eR:function eR(a,b){this.a=a
this.b=b},
pE(a,b){var s=0,r=A.r(t.H),q,p,o
var $async$pE=A.t(function(c,d){if(c===1)return A.o(d,r)
for(;;)switch(s){case 0:q=new A.i2(new A.pF(),new A.pG(a,b))
p=v.G._flutter
o=p==null?null:p.loader
s=o==null||!("didCreateEngineInitializer" in o)?2:4
break
case 2:s=5
return A.k(q.b2(),$async$pE)
case 5:s=3
break
case 4:o.didCreateEngineInitializer(q.kB())
case 3:return A.p(null,r)}})
return A.q($async$pE,r)},
ib:function ib(a){this.b=a},
dc:function dc(a,b){this.a=a
this.b=b},
bm:function bm(a,b){this.a=a
this.b=b},
ii:function ii(){this.f=this.d=this.b=$},
pF:function pF(){},
pG:function pG(a,b){this.a=a
this.b=b},
no:function no(){},
z8(){var s,r=A.e([],t.a),q=new A.Q(r)
q.fW(1)
s=new A.h3()
if(!B.b.E(r,s))r.push(s)
$.hN().a.j(0,A.aB(t.en),q)
$.C=q
r=t.Y
new A.f2(A.e([],r),A.e([],r)).br().bV(new A.q1())},
q1:function q1(){},
f2:function f2(a,b){var _=this
_.b=_.a=$
_.c=null
_.d=a
_.e=null
_.f=b
_.r=null
_.w=!1
_.x=$
_.y=null},
j0:function j0(a){this.a=a},
j1:function j1(a){this.a=a},
j_:function j_(a){this.a=a},
iJ:function iJ(){},
iK:function iK(){},
iL:function iL(a){this.a=a},
iP:function iP(){},
iS:function iS(a,b,c){this.a=a
this.b=b
this.c=c},
iT:function iT(a,b,c){this.a=a
this.b=b
this.c=c},
iU:function iU(a){this.a=a},
iR:function iR(a){this.a=a},
iV:function iV(a){this.a=a},
iQ:function iQ(a){this.a=a},
iW:function iW(a,b){this.a=a
this.b=b},
iX:function iX(a){this.a=a},
iY:function iY(a,b){this.a=a
this.b=b},
iZ:function iZ(a){this.a=a},
iN:function iN(){},
iM:function iM(a,b,c){this.a=a
this.b=b
this.c=c},
iO:function iO(a){this.a=a},
Q:function Q(a){this.a=1
this.b=a},
n8:function n8(a,b){this.a=a
this.b=b},
id:function id(a){this.a=a
this.b=null},
ie:function ie(a){this.a=a},
nd:function nd(a){this.a=a},
mk:function mk(a,b){this.a=a
this.b=b},
dD:function dD(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
qZ(a,b){var s,r,q,p,o,n,m,l,k=J.b2(a)
if(J.vq(k,"429"))return"Too many attempts \u2014 please wait a minute and try again."
s=J.vr(k,"{")
if(s>=0)try{r=t.P.a(B.e.U(J.vu(k,s),null))
n=J.b1(r,"message")
q=n==null?J.b1(r,"error"):n
if(typeof q=="string"&&q.length!==0)return q
p=J.b1(r,"errors")
if(t.f.b(p)){m=p
m=m.gK(m)}else m=!1
if(m){m=p.gag()
o=m.gY(m)
if(t.j.b(o)&&J.rx(o)&&typeof J.hP(o)=="string"){m=A.aP(J.hP(o))
return m}if(typeof o=="string"&&o.length!==0)return o}}catch(l){}return b},
nx:function nx(a){this.a=a},
bB:function bB(a,b,c){var _=this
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
i_:function i_(a,b,c){this.a=a
this.b=b
this.c=c},
i0:function i0(a,b){this.a=a
this.b=b},
i1:function i1(a,b){this.a=a
this.b=b},
hi:function hi(a,b){this.a=a
this.b=b},
h3:function h3(){this.a=$},
qh(a){var s,r,q,p,o,n,m=a.h(0,"sheet")
if(t.f.b(m)){s=A.O(m.h(0,"w"))
if(s==null)s=null
r=A.O(m.h(0,"h"))
if(r==null)r=null
if(s!=null&&r!=null&&s>0&&r>0){q=m.h(0,"unit")
p=A.a(q==null?"in":q)
A:{if("mm"===p){q=0.03937007874015748
break A}if("cm"===p){q=0.39370078740157477
break A}if("pt"===p){q=0.013888888888888888
break A}if("px"===p){q=0.010416666666666666
break A}q=1
break A}o=m.h(0,"label")
return new A.em(r*q,A.a(o==null?"Custom sheet":o),s*q)}}q=a.h(0,"size")
n=B.C.h(0,A.a(q==null?"bmh_fold":q))
if(n==null)n=B.a7
q=A.ba(n.h(0,"w"))
return new A.em(A.ba(n.h(0,"h")),A.a(n.h(0,"label")),q)},
qi(a){var s=A.qh(a)
return s.c/s.a},
ao(a,b){var s=v.G.document.createElement(a)
if(b!=null)s.textContent=b
return s},
rR(a,b,c,d){var s,r,q,p,o,n=A.ao("div",null)
n.style.cssText=u.N+A.a(A.qi(c))+u.D
s=A.ao("div","Page "+(d+1))
s.style.cssText="position:absolute;top:4px;right:8px;font-size:0.65rem;opacity:0.4;"
n.append(s)
s=t.g.a(a.h(0,"frames"))
if(s==null)s=B.f
s=J.al(s,t.f)
r=J.T(s.a)
s=s.$ti
q=new A.b8(r,s.i("b8<1>"))
s=s.c
p=t.N
o=t.z
while(q.m())n.append(A.qg(s.a(r.gn()).v(0,p,o),b))
return n},
vW(a,b,c){var s,r,q,p,o=A.ao("div",null),n=J.al(a,t.f)
n=A.ad(n,new A.lx(),n.$ti.i("d.E"),t.P)
s=A.P(n,A.i(n).i("d.E"))
r=s.length
q=new A.ly(r,s,b,c,o)
for(n=r-1,p=0;p<r;++p){if(n-p<=p)break
q.$2$withBack(p,!0)}if((r&1)===1)q.$2$withBack(r/2|0,!1)
return o},
qg(b3,b4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1="div",a2=null,a3="bg",a4="white-space:pre-wrap;",a5="color",a6="font",a7="size",a8="caption",a9="font-size:0.7rem;",b0="font-weight:700;font-size:0.74rem;margin-bottom:1px;",b1=new A.lz(b3),b2=A.ao(a1,a2)
b2.style.cssText="position:absolute;left:"+A.a(b1.$1("x"))+"%;top:"+A.a(b1.$1("y"))+"%;width:"+A.a(b1.$1("w"))+"%;height:"+A.a(b1.$1("h"))+"%;border:1px dashed rgba(0,0,0,0.45);border-radius:3px;padding:4px;overflow:hidden;font-size:0.72rem;line-height:1.35;background:rgba(255,255,255,0.6);box-sizing:border-box;display:flex;flex-direction:column;"
s=new A.lA(b3)
if(J.W(s.$1(a3))!==0)b2.style.background=s.$1(a3)
r=b3.h(0,"type")
switch(A.a(r==null?"doc":r)){case"asset":r=b3.h(0,"ref")
q=A.a(r==null?"":r)
if(q.length!==0){p=v.G.document.createElement("img")
p.src=q
p.draggable=!1
p.style.cssText="width:100%;height:calc(100% - 12px);object-fit:cover;border-radius:2px;"
b2.append(p)}break
case"text":r=J.W(s.$1(a5))!==0?a4+("color:"+A.a(s.$1(a5))+";"):a4
if(J.W(s.$1(a6))!==0)r+="font-family:"+A.a(s.$1(a6))+";"
o=A.O(b3.h(0,a7))
if(o==null)o=a2
if(o!=null)r+="font-size:"+A.a(o)+"px;line-height:1.3;"
if(J.W(s.$1("align"))!==0)r+="text-align:"+A.a(s.$1("align"))+";"
n=b3.h(0,"text")
n=A.a(n==null?"":n)
m=b3.h(0,a8)
n=A.ao(a1,n+(J.b2(m==null?"":m).length!==0?"\n"+A.a(b3.h(0,a8)):""))
n.style.cssText=r.charCodeAt(0)==0?r:r
b2.append(n)
break
case"shape":r=b3.h(0,"shape")
l=A.a(r==null?"rect":r)
k=J.W(s.$1(a3))!==0?s.$1(a3):"rgba(0,0,0,0.22)"
j=J.W(s.$1(a5))!==0?s.$1(a5):"rgba(0,0,0,0.5)"
i=A.ao(a1,a2)
r=i.style
n=l==="ellipse"?"50%":"4px"
r.cssText="flex:1;min-height:0;border:2px solid "+j+";background:"+k+";border-radius:"+n+";display:flex;align-items:center;justify-content:center;"
n=b3.h(0,"text")
h=A.a(n==null?"":n)
if(h.length!==0){r=J.W(s.$1(a6))!==0?a9+("font-family:"+A.a(s.$1(a6))+";"):a9
if(A.O(b3.h(0,a7))!=null)r+="font-size:"+A.a(A.ba(b3.h(0,a7)))+"px;"
n=A.ao(a1,h)
n.style.cssText=r.charCodeAt(0)==0?r:r
i.append(n)}b2.append(i)
break
default:r=b3.h(0,"ref")
q=A.a(r==null?"":r)
g=b4.h(0,q)
if(g==null){r=A.ao(a1,"\u26a0 "+q+" (not found)")
r.style.cssText="color:crimson;"
b2.append(r)}else{r=A.O(b3.h(0,"columns"))
f=r==null?a2:B.c.am(r)
if(f==null)f=1
if(J.B(b3.h(0,"headline"),!0)){r=J.W(s.$1(a5))!==0?b0+("color:"+A.a(s.$1(a5))+";"):b0
if(J.W(s.$1(a6))!==0)r+="font-family:"+A.a(s.$1(a6))+";"
n=g.h(0,"title")
n=A.ao(a1,A.a(n==null?"(untitled)":n))
n.style.cssText=r.charCodeAt(0)==0?r:r
b2.append(n)}r=g.h(0,"body")
e=A.a(r==null?"":r)
e=A.ww(e)?e:A.wv(e)
d=b3.h(0,"from")
c=b3.h(0,"to")
r=d==null
if(!r||c!=null){A.O(d)
r=r?a2:B.c.am(d)
A.O(c)
e=A.vX(e,r,c==null?a2:B.c.am(c))}b=A.ao(a1,a2)
b.className="fp-doc-body"
b.innerHTML=e
a=A.O(b3.h(0,a7))
if(a==null)a=a2
r="flex:1;min-height:0;overflow:hidden;font-size:0.64rem;line-height:1.4;"+(f>1?"column-count:"+f+";column-gap:10px;":"")
if(J.W(s.$1(a6))!==0)r+="font-family:"+A.a(s.$1(a6))+";"
if(a!=null){r+="font-size:"+A.a(a)+"px;"
b.setAttribute("data-fp-fixed","1")}b.style.cssText=r.charCodeAt(0)==0?r:r
b2.append(b)}r=b3.h(0,a8)
a0=A.a(r==null?"":r)
if(a0.length!==0){r=A.ao(a1,a0)
r.style.cssText="font-size:0.62rem;font-style:italic;opacity:0.6;margin-top:2px;"
b2.append(r)}}return b2},
vX(a,b,c){var s,r,q,p,o,n,m,l=A.ao("div",null)
l.innerHTML=a
s=A.e([],t.O)
for(r=0;r<l.children.length;++r){q=l.children.item(r)
if(q!=null)s.push(q)}p=s.length
if(p===0)return a
o=B.d.T(b==null?0:b,0,p)
p=c==null?s.length:c
n=B.d.T(p,0,s.length)
if(n<=o)return""
m=A.ao("div",null)
for(r=o;r<n;++r)m.append(s[r])
return A.a(m.innerHTML)},
qf(a,b){var s,r,q,p,o=t.N,n=A.y(o,t.P)
for(s=J.T(a);s.m();){r=s.gn()
n.j(0,A.a(r.h(0,"slug")),r)}s=t.g.a(b.h(0,"resolved"))
s=J.T(s==null?B.f:s)
r=t.f
q=t.z
while(s.m()){p=s.gn()
if(r.b(p))n.j(0,A.a(p.h(0,"slug")),p.v(0,o,q))}return n},
fe(a){var s=0,r=A.r(t.H),q,p,o,n,m
var $async$fe=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:m=a.querySelectorAll(".fp-doc-body")
for(q=0;q<m.length;++q){p=m.item(q)
if(p!=null){o=A.aq(p,"HTMLElement")
o=!o||p.clientHeight<=0||p.hasAttribute("data-fp-fixed")}else o=!0
if(o)continue
for(n=10.5;n>6;){p.style.fontSize=A.a(n)+"px"
if(p.scrollHeight<=p.clientHeight+1&&p.scrollWidth<=p.clientWidth+1)break
n-=0.6}p.style.fontSize=A.a(n)+"px"}return A.p(null,r)}})
return A.q($async$fe,r)},
lx:function lx(){},
ly:function ly(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
lz:function lz(a){this.a=a},
lA:function lA(a){this.a=a},
j(a,b,c){var s=v.G.document.createElement(a)
if(b!=null)s.className=b
if(c!=null)s.textContent=c
return s},
fd:function fd(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=!1
_.x=_.w=_.r=null
_.z=_.y=-1
_.Q=f
_.as=g
_.at=h
_.ax=null
_.ch=_.ay=!1
_.CW=1
_.cx=0},
jA:function jA(a){this.a=a},
jB:function jB(a){this.a=a},
kY:function kY(){},
kZ:function kZ(){},
jz:function jz(){},
kO:function kO(){},
kN:function kN(){},
lr:function lr(a){this.a=a},
ls:function ls(){},
lq:function lq(a,b){this.a=a
this.b=b},
l9:function l9(a,b,c){this.a=a
this.b=b
this.c=c},
la:function la(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
lb:function lb(a,b,c){this.a=a
this.b=b
this.c=c},
li:function li(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
l8:function l8(){},
lj:function lj(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
lk:function lk(a){this.a=a},
ll:function ll(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
l6:function l6(a){this.a=a},
l7:function l7(){},
lm:function lm(a,b){this.a=a
this.b=b},
l5:function l5(a,b,c){this.a=a
this.b=b
this.c=c},
ln:function ln(a,b){this.a=a
this.b=b},
l2:function l2(a){this.a=a},
l3:function l3(){},
l4:function l4(a,b){this.a=a
this.b=b},
lo:function lo(a,b,c){this.a=a
this.b=b
this.c=c},
lp:function lp(a){this.a=a},
lc:function lc(a){this.a=a},
ld:function ld(a){this.a=a},
le:function le(a){this.a=a},
lf:function lf(a,b,c){this.a=a
this.b=b
this.c=c},
l1:function l1(a,b,c){this.a=a
this.b=b
this.c=c},
lg:function lg(a){this.a=a},
lh:function lh(a){this.a=a},
kK:function kK(){},
kF:function kF(){},
kL:function kL(a){this.a=a},
kM:function kM(a){this.a=a},
kG:function kG(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
kE:function kE(a){this.a=a},
kH:function kH(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
kD:function kD(a){this.a=a},
kI:function kI(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
kB:function kB(){},
kC:function kC(a){this.a=a},
kJ:function kJ(a,b,c){this.a=a
this.b=b
this.c=c},
kt:function kt(a){this.a=a},
ku:function ku(a){this.a=a},
k7:function k7(a,b,c){this.a=a
this.b=b
this.c=c},
jU:function jU(a,b){this.a=a
this.b=b},
k8:function k8(a,b,c){this.a=a
this.b=b
this.c=c},
jS:function jS(a,b){this.a=a
this.b=b},
k9:function k9(){},
kk:function kk(a,b,c){this.a=a
this.b=b
this.c=c},
jR:function jR(a,b){this.a=a
this.b=b},
km:function km(a,b,c){this.a=a
this.b=b
this.c=c},
jQ:function jQ(a,b){this.a=a
this.b=b},
jF:function jF(a,b){this.a=a
this.b=b},
kn:function kn(a,b,c){this.a=a
this.b=b
this.c=c},
jP:function jP(a,b){this.a=a
this.b=b},
ko:function ko(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
jO:function jO(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kp:function kp(a,b,c){this.a=a
this.b=b
this.c=c},
jN:function jN(a,b){this.a=a
this.b=b},
kq:function kq(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jM:function jM(a,b,c){this.a=a
this.b=b
this.c=c},
kr:function kr(a,b,c){this.a=a
this.b=b
this.c=c},
jL:function jL(a,b){this.a=a
this.b=b},
ks:function ks(a,b,c){this.a=a
this.b=b
this.c=c},
jK:function jK(a,b){this.a=a
this.b=b},
ka:function ka(a,b,c){this.a=a
this.b=b
this.c=c},
jJ:function jJ(a,b){this.a=a
this.b=b},
kv:function kv(){},
k4:function k4(a,b){this.a=a
this.b=b},
k6:function k6(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
k5:function k5(a,b,c){this.a=a
this.b=b
this.c=c},
k1:function k1(a,b){this.a=a
this.b=b},
k3:function k3(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
k2:function k2(a,b,c){this.a=a
this.b=b
this.c=c},
kb:function kb(a,b,c){this.a=a
this.b=b
this.c=c},
k0:function k0(a,b){this.a=a
this.b=b},
kc:function kc(a){this.a=a},
kd:function kd(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jY:function jY(a){this.a=a},
jZ:function jZ(){},
k_:function k_(a,b){this.a=a
this.b=b},
ke:function ke(a,b){this.a=a
this.b=b},
jX:function jX(a,b,c){this.a=a
this.b=b
this.c=c},
kf:function kf(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jW:function jW(a,b,c){this.a=a
this.b=b
this.c=c},
jE:function jE(a){this.a=a},
kg:function kg(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jV:function jV(a,b,c){this.a=a
this.b=b
this.c=c},
kh:function kh(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jT:function jT(a,b,c){this.a=a
this.b=b
this.c=c},
ki:function ki(a,b,c){this.a=a
this.b=b
this.c=c},
jI:function jI(a,b){this.a=a
this.b=b},
kj:function kj(a,b,c){this.a=a
this.b=b
this.c=c},
jH:function jH(a,b){this.a=a
this.b=b},
jD:function jD(){},
kl:function kl(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
jG:function jG(a,b,c){this.a=a
this.b=b
this.c=c},
jC:function jC(a){this.a=a},
l_:function l_(){},
l0:function l0(a,b){this.a=a
this.b=b},
jy:function jy(){},
jo:function jo(a,b){this.a=a
this.b=b},
jp:function jp(a,b){this.a=a
this.b=b},
jq:function jq(a){this.a=a},
jr:function jr(){},
js:function js(a){this.a=a},
jt:function jt(){},
ju:function ju(a){this.a=a},
jv:function jv(){},
jw:function jw(a){this.a=a},
jx:function jx(){},
ky:function ky(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kz:function kz(a,b,c){this.a=a
this.b=b
this.c=c},
kx:function kx(a,b,c){this.a=a
this.b=b
this.c=c},
kw:function kw(a){this.a=a},
kA:function kA(){},
kR:function kR(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
kX:function kX(){},
kT:function kT(a,b){this.a=a
this.b=b},
kS:function kS(){},
kW:function kW(a,b){this.a=a
this.b=b},
kU:function kU(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){var _=this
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
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=r
_.cx=s},
kV:function kV(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
kP:function kP(a){this.a=a},
kQ:function kQ(a){this.a=a},
vV(a,b,c){var s,r,q,p,o,n,m=v.G,l=m.document.createElement("div")
l.style.cssText="position:absolute;top:6px;left:8px;display:flex;gap:0.3rem;z-index:5;"
l.className="fp-export-bar"
for(s=[B.c2,B.c4],r=0;r<2;++r){q={}
p=s[r]
q.a=null
o=p.a
q.a=p.b
n=m.document.createElement("button")
n.className="trellis-btn trellis-btn-sm"
n.textContent=o
n.style.cssText="font-size:0.62rem;padding:0.1rem 0.4rem;opacity:0.85;"
n.title="Download this sheet as "+o
A.w(n,"click",new A.lu(q,n,a,b,c),!1)
l.append(n)}a.append(l)},
rO(a){return new A.hr(816/A.qi(a),816)},
rQ(a,b,c){var s,r,q,p,o,n,m=A.rO(b),l=a.cloneNode(!0),k=m.b
l.style.width=""+k+"px"
s=m.a
l.style.height=A.a(s)+"px"
l.style.margin="0"
l.style.maxWidth="none"
r=l.querySelector(".fp-export-bar")
if(r!=null)r.remove()
q=v.G.window.location.origin
for(r=new A.d_(A.uz(l,"img").a());r.m();){p=r.b
o=p.getAttribute("src")
if(o==null)o=""
if(B.a.F(o,"/"))p.setAttribute("src",q+o)
p.setAttribute("crossorigin","anonymous")}r=A.bT(l.outerHTML)
n=r==null?null:r
if(n==null)n=""
A.wB(0,0,n.length,"startIndex")
n=A.vU(A.aL(A.zh(n,"<div",'<div xmlns="http://www.w3.org/1999/xhtml"',0),A.X("<(area|base|br|col|embed|hr|img|input|link|meta|param|source|track|wbr)(\\s[^<>]*?)?/?>",!1),new A.lw(),null))
return'<svg xmlns="http://www.w3.org/2000/svg" width="'+B.d.ae(k*c)+'" height="'+B.c.ae(s*c)+'" viewBox="0 0 '+B.d.ae(k)+" "+B.c.ae(s)+'"><foreignObject width="100%" height="100%">'+n+"</foreignObject></svg>"},
lv(a,b){var s=0,r=A.r(t.dk),q,p=2,o=[],n,m,l,k,j,i,h
var $async$lv=A.t(function(c,d){if(c===1){o.push(d)
s=p}for(;;)switch(s){case 0:k=A.rO(b)
j=v.G
i=j.document.createElement("img")
i.src="data:image/svg+xml;charset=utf-8,"+A.eC(2,A.rQ(a,b,2),B.k,!1)
p=4
s=7
return A.k(A.bV(i.decode(),t.X),$async$lv)
case 7:n=j.document.createElement("canvas")
n.width=B.d.ae(k.b*2)
n.height=B.c.ae(k.a*2)
m=n.getContext("2d")
if(m==null){q=null
s=1
break}A.um(m,"drawImage",[i,0,0,n.width,n.height])
j=n.toDataURL("image/png")
q=j
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
q=null
s=1
break
s=6
break
case 3:s=2
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$lv,r)},
vU(a){return A.aL(a,$.uI(),new A.lt(),null)},
rP(a,b){var s=v.G,r=s.document.createElement("a")
r.href=a
r.download=b
s=s.document.body
if(s!=null)s.append(r)
r.click()
r.remove()},
lu:function lu(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
lw:function lw(){},
lt:function lt(){},
mG(a,b,c){var s=0,r=A.r(t.H),q,p
var $async$mG=A.t(function(d,e){if(d===1)return A.o(e,r)
for(;;)switch(s){case 0:$.qy=b
$.dM=a
$.qz=c
$.cN=""
$.qw=!1
q=v.G
if(q.document.getElementById("opa-image-picker-host")==null){p=q.document.createElement("div")
p.id="opa-image-picker-host"
q=q.document.body
if(q!=null)q.append(p)}A.dN()
s=2
return A.k(A.fH(),$async$mG)
case 2:A.dN()
return A.p(null,r)}})
return A.q($async$mG,r)},
qA(){var s=v.G.document.getElementById("opa-image-picker-host")
if(s!=null)s.remove()},
fH(){var s=0,r=A.r(t.H),q=1,p=[],o=[],n,m,l,k,j,i,h,g,f,e,d,c,b,a
var $async$fH=A.t(function(a0,a1){if(a0===1){p.push(a1)
s=q}for(;;)switch(s){case 0:$.qx=!0
q=3
h=$.hN().dr(t.J)
g=$.dM
s=6
return A.k(h.bA(g.length===0?"/assets/user":"/assets/user?asset_type="+g),$async$fH)
case 6:n=a1
h=J.al(n,t.f)
h=A.ad(h,new A.mD(),h.$ti.i("d.E"),t.P)
f=A.P(h,A.i(h).i("d.E"))
m=f
h=$.qz
l=A.wd(h,A.ai(h).c)
k=A.e([],t.Y)
for(h=$.qz,g=h.length,e=t.N,d=t.z,c=0;c<h.length;h.length===g||(0,A.D)(h),++c){j=h[c]
J.cv(k,A.ab(["url",j,"name",B.b.gaH(J.vt(j,"/")),"asset_type",$.dM],e,d))}h=m
J.rt(k,new A.bx(h,new A.mE(l),A.ai(h).i("bx<1>")))
$.qv=k
o.push(5)
s=4
break
case 3:q=2
a=p.pop()
i=A.N(a)
k=A.a(i)
h=$.C
if(h==null)h=$.C=new A.Q(A.e([],t.a))
h.fF("Image picker: failed to load media library: "+k,null,null,null)
$.qv=A.e([],t.Y)
$.cN="Could not load your media library \u2014 you can still upload."
o.push(5)
s=4
break
case 2:o=[1]
case 4:q=1
$.qx=!1
s=o.pop()
break
case 5:return A.p(null,r)
case 1:return A.o(p.at(-1),r)}})
return A.q($async$fH,r)},
dN(){var s,r,q,p,o=v.G.document.getElementById("opa-image-picker-host")
if(o==null)return
s=$.dM
if(s.length===0)s="media"
if($.qx)r='<p class="opa-picker-status">Loading '+s+"\u2026</p>"
else{q=$.qv
r=q.length===0?'<p class="opa-picker-status">No uploaded '+s+" yet \u2014 upload one above.</p>":'<div class="opa-picker-grid">'+new A.a1(q,A.z0(),A.ai(q).i("a1<1,c>")).c4(0)+"</div>"}q=$.dM
p=q.length===0?"media":q
o.innerHTML='      <div class="opa-picker-backdrop">\n        <div class="opa-picker" role="dialog" aria-modal="true">\n          <div class="opa-picker-header">\n            <h3>Choose '+p+'</h3>\n            <button type="button" class="opa-modal-close" data-ip="close" aria-label="Close">\xd7</button>\n          </div>\n          <div class="opa-picker-upload">\n            <input type="file" id="opa-ip-file" accept="'+A.wp(q)+'" class="opa-input">\n            <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-ip="upload">Upload</button>\n            <span class="opa-picker-status">'+A.cM($.cN)+"</span>\n          </div>\n          "+r+"\n        </div>\n      </div>"
A.ws(o)},
wr(a){var s,r,q,p=a.h(0,"url"),o=A.a(p==null?"":p)
p=a.h(0,"name")
s=A.a(p==null?"file":p)
p=a.h(0,"asset_type")
r=A.a(p==null?A.wq(o):p)
if(r==="image"||o.length===0)q=o.length===0?'<div class="opa-picker-tile-empty"></div>':'<img src="'+A.cM(o)+'" alt="'+A.cM(s)+'" loading="lazy">'
else q='<div class="opa-picker-tile-file"><span class="opa-picker-tile-type">'+A.cM(r.toUpperCase())+'</span><span class="opa-picker-tile-name">'+A.cM(s)+"</span></div>"
return'<button type="button" class="opa-picker-tile" data-ip="pick" data-url="'+A.cM(o)+'" title="'+A.cM(s)+'">'+q+"</button>"},
wq(a){var s,r=B.b.gaH(a.split(".")).toLowerCase()
A:{if("jpg"===r||"jpeg"===r||"png"===r||"webp"===r||"gif"===r||"svg"===r){s="image"
break A}if("mp4"===r||"webm"===r||"mov"===r){s="video"
break A}if("mp3"===r||"wav"===r||"ogg"===r||"m4a"===r||"flac"===r){s="audio"
break A}s="file"
break A}return s},
wp(a){var s
A:{if("image"===a){s="image/jpeg,image/png,image/webp,image/gif,image/svg+xml"
break A}if("video"===a){s="video/mp4,video/webm,video/quicktime,.mov"
break A}if("audio"===a){s="audio/mpeg,audio/mp3,audio/wav,audio/x-wav,audio/ogg,audio/mp4,audio/x-m4a,audio/flac,.mp3,.wav,.ogg,.m4a,.flac"
break A}if("file"===a){s="image/jpeg,image/png,image/webp,image/gif,video/mp4,video/webm,audio/mpeg,audio/wav,audio/ogg,application/pdf"
break A}s="image/jpeg,image/png,image/webp,image/gif,image/svg+xml,video/mp4,video/webm,video/quicktime,audio/mpeg,audio/wav,audio/ogg,audio/mp4,audio/flac,application/pdf"
break A}return s},
ws(a){if($.qw)return
$.qw=!0
a.addEventListener("click",A.a0(new A.mF()))},
fG(){var s=0,r=A.r(t.H),q,p=2,o=[],n,m,l,k,j,i,h,g,f,e,d,c,b
var $async$fG=A.t(function(a,a0){if(a===1){o.push(a0)
s=p}for(;;)switch(s){case 0:c=v.G.document.getElementById("opa-ip-file")
if(c==null||!J.B(c.tagName,"INPUT")){s=1
break}g=c.files
if(g==null||J.B(g.length,0)){$.cN="Choose a file first."
A.dN()
s=1
break}n=g.item(0)
if(n==null){s=1
break}$.cN="Uploading\u2026"
A.dN()
p=4
f=$.dM
m=f.length===0?"/assets/user":"/assets/user?asset_type="+f
s=7
return A.k($.hN().dr(t.J).dq(m,n,"file"),$async$fG)
case 7:l=a0
k=B.e.U(l,null)
if(t.f.b(k)){f=k.h(0,"url")
e=A.a(f==null?"":f)}else e=""
j=e
if(J.W(j)!==0){i=$.qy
A.qA()
f=i
if(f!=null)f.$1(j)
s=1
break}s=8
return A.k(A.fH(),$async$fG)
case 8:$.cN="Uploaded."
A.dN()
p=2
s=6
break
case 4:p=3
b=o.pop()
h=A.N(b)
$.cN="Upload failed: "+A.a(h)
A.dN()
s=6
break
case 3:s=2
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$fG,r)},
mD:function mD(){},
mE:function mE(a){this.a=a},
mF:function mF(){},
ww(a){var s,r=B.a.kS(a)
if(B.a.F(r,"<"))return!0
if($.uK().eO(0,r).gk(0)>=2){s=A.X("</[a-zA-Z]",!0)
s=s.b.test(r)}else s=!1
return s},
wv(a){var s,r,q,p,o,n,m,l,k="^[-*+]\\s+(.*)$",j="^\\d{1,9}[.)]\\s+(.*)$",i=A.au(a,"\r\n","\n").split("\n"),h=new A.a6(""),g=t.s,f=A.e([],g),e=new A.mT(f,h),d=new A.mU(h),c=A.e([],g)
for(s=0;r=i.length,s<r;){q=B.a.ce(i[s])
if(q.length===0){e.$0()
d.$1(c);++s
continue}if(B.a.F(q,"```")){e.$0()
d.$1(c);++s
p=""
for(;;){if(!(s<r&&!B.a.F(B.a.an(i[s]),"```")))break
p+=i[s]+"\n";++s}++s
r=B.a.ce(p.charCodeAt(0)==0?p:p)
r=A.au(r,"&","&amp;")
r=A.au(r,"<","&lt;")
r=A.au(r,">","&gt;")
r="<pre><code>"+A.au(r,'"',"&quot;")+"</code></pre>"
h.a+=r
continue}o=A.X("^(#{1,6})\\s+(.*)$",!0).aQ(q)
if(o!=null){e.$0()
d.$1(c)
r=o.b
p=""+r[1].length
r=r[2]
r.toString
p="<h"+p+">"+A.fI(r)+"</h"+p+">"
h.a+=p;++s
continue}p=A.X("^(---|\\*\\*\\*|___)\\s*$",!0)
if(p.b.test(q)){e.$0()
d.$1(c)
h.a+="<hr>";++s
continue}n=A.X("^>\\s?(.*)$",!0).aQ(q)
if(n!=null){e.$0()
r=n.b[1]
r.toString
c.push(r);++s
continue}if(A.X(k,!0).aQ(q)!=null){e.$0()
d.$1(c)
m=A.e([],g)
while(s<r){l=A.X(k,!0).aQ(B.a.ce(i[s]))
if(l==null)break
p=l.b[1]
p.toString
m.push("<li>"+A.fI(p)+"</li>");++s}r="<ul>"+B.b.c4(m)+"</ul>"
h.a+=r
continue}if(A.X(j,!0).aQ(q)!=null){e.$0()
d.$1(c)
m=A.e([],g)
while(s<r){l=A.X(j,!0).aQ(B.a.ce(i[s]))
if(l==null)break
p=l.b[1]
p.toString
m.push("<li>"+A.fI(p)+"</li>");++s}r="<ol>"+B.b.c4(m)+"</ol>"
h.a+=r
continue}if(c.length!==0)d.$1(c)
f.push(q);++s}e.$0()
d.$1(c)
g=h.a
return g.charCodeAt(0)==0?g:g},
fI(a){var s=null,r=A.e([],t.s),q=A.wu(A.aL(A.aL(a,$.uJ(),new A.mH(r),s),A.X("\\\\(.)",!0),new A.mI(),s))
return A.aL(A.aL(A.aL(A.aL(A.aL(A.aL(A.aL(A.aL(A.aL(A.aL(A.au(q,"\n","<br>"),A.X("!\\[([^\\]]*)\\]\\(([^)\\s]+)\\)",!0),new A.mJ(),s),A.X("\\[([^\\]]+)\\]\\(([^)\\s]+)\\)",!0),new A.mL(),s),A.X("`([^`\\n]+)`",!0),new A.mM(),s),A.X("\\*\\*([^*]+)\\*\\*",!0),new A.mN(),s),A.X("__([^_]+)__",!0),new A.mO(),s),A.X("\\*([^*\\n]+)\\*",!0),new A.mP(),s),A.X("_([^_\\n]+)_",!0),new A.mQ(),s),A.X("~~([^~\\n]+)~~",!0),new A.mR(),s),A.X("\x01(\\d+)\x02",!0),new A.mS(),s),A.X("\x03(\\d+)\x04",!0),new A.mK(r),s)},
t4(a){var s,r=B.a.an(a)
if(r.length===0)return null
s=$.uL().aQ(r)
if(s==null)return r
return B.cg.E(0,s.b[1].toLowerCase())?r:null},
wu(a){var s=A.au(a,"&","&amp;")
s=A.au(s,"<","&lt;")
s=A.au(s,">","&gt;")
return A.au(s,'"',"&quot;")},
wt(a){var s
A:{if("&"===a){s="&amp;"
break A}if("<"===a){s="&lt;"
break A}if(">"===a){s="&gt;"
break A}if('"'===a){s="&quot;"
break A}s=a
break A}return s},
mT:function mT(a,b){this.a=a
this.b=b},
mU:function mU(a){this.a=a},
mH:function mH(a){this.a=a},
mI:function mI(){},
mJ:function mJ(){},
mL:function mL(){},
mM:function mM(){},
mN:function mN(){},
mO:function mO(){},
mP:function mP(){},
mQ:function mQ(){},
mR:function mR(){},
mS:function mS(){},
mK:function mK(a){this.a=a},
ze(a){var s,r,q,p
if(a===B.a5)return A.yn()
else{s=v.G
r=s.document.createElement("div")
r.className="login-container"
q=s.document.createElement("div")
q.className="login-header"
p=s.document.createElement("h1")
p.textContent="Trellis Dashboard"
q.append(p)
r.append(q)
r.append(A.qS(!0))
return r}},
yn(){var s,r,q,p,o,n=v.G,m=n.document.createElement("div")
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
A.w(p,"click",new A.px(m),!1)
r.append(p)
s.append(r)
o=n.document.createElement("div")
o.className="login-modal-body"
o.append(A.qS(!1))
s.append(o)
m.append(s)
A.w(m,"click",new A.py(m),!1)
return m},
d1(a){a.setAttribute("autocomplete","off")
a.readOnly=!0
a.addEventListener("focusin",A.a0(new A.oY(a)))},
qS(a){var s,r,q,p,o,n,m,l,k,j,i="login-page-email",h="login-email",g="login-page-password",f="login-password",e=v.G,d=e.document.createElement("form"),c=a?"login-page-form":"login-form"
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
A.d1(q)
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
A.d1(n)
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
A.w(k,"click",new A.p7(d,a),!1)
d.append(k)
j=e.document.createElement("a")
j.href="#"
j.textContent="Email me a sign-in link"
j.className="login-toggle-link"
A.w(j,"click",new A.p8(d,a),!1)
d.append(j)
A.w(d,"submit",new A.p9(q,n,m,a,l),!1)
return d},
xP(a){var s,r,q,p,o,n,m,l="magic-page-email",k="magic-email",j=v.G,i=j.document.createElement("form"),h=a?"magic-page-form":"magic-form"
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
A.d1(q)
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
A.w(m,"click",new A.pa(i,a),!1)
i.append(m)
A.w(i,"submit",new A.pb(q,p,o,a,n),!1)
return i},
xQ(a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d="register-page-name",c="register-name",b="register-page-email",a="register-email",a0="register-page-password",a1="register-password",a2="register-page-password-confirm",a3="register-password-confirm",a4=v.G,a5=a4.document.createElement("form"),a6=a7?"register-page-form":"register-form"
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
A.d1(q)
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
A.d1(n)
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
A.d1(k)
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
A.d1(h)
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
A.w(e,"click",new A.pc(a5,a7),!1)
a5.append(e)
A.w(a5,"submit",new A.pd(q,n,k,h,g,a7,f),!1)
return a5},
pA(a,b,c){var s,r=a.parentNode
if(r==null)return
a.remove()
A:{if("register"===c){s=A.xQ(b)
break A}if("magic"===c){s=A.xP(b)
break A}s=A.qS(b)
break A}r.appendChild(s)},
ua(){var s,r,q=A.qF().gdh().h(0,"next")
if(q!=null&&B.a.F(q,"/")&&!B.a.F(q,"//"))return q
s=v.G.window
r=s.__trellisPostAuthNext
s.__trellisPostAuthNext=null
if(typeof r=="string")if(B.a.F(r,"/")&&!B.a.F(r,"//"))return r
return"/dashboard"},
xZ(a,b,c,d,e){var s,r=null,q=$.C;(q==null?$.C=new A.Q(A.e([],t.a)):q).b4("User action: login_attempt",r,r,r)
e.disabled=!0
s=v.G.document.querySelector('meta[name="api-url"]')
if(s==null)s=A.aZ(s)
new A.bB(s.content,new A.aD(A.f1(0,0,!1),0,!1),A.dB(r,t.v)).aR("/auth/login",A.ab(["email",a,"password",b],t.N,t.z)).af(new A.pg(d,e,c),t.b).bV(new A.ph(e,c))},
y_(a,b,c,d,e){var s,r=null,q=$.C;(q==null?$.C=new A.Q(A.e([],t.a)):q).b4("User action: magic_link_request",r,r,r)
e.disabled=!0
b.style.display="none"
c.style.display="none"
s=v.G.document.querySelector('meta[name="api-url"]')
if(s==null)s=A.aZ(s)
new A.bB(s.content,new A.aD(A.f1(0,0,!1),0,!1),A.dB(r,t.v)).aR("/auth/magic-link",A.ab(["email",a],t.N,t.z)).af(new A.pi(e,c),t.b).bV(new A.pj(e,b))},
y0(a,b,c,d,e,f,g){var s,r=null,q=$.C;(q==null?$.C=new A.Q(A.e([],t.a)):q).b4("User action: register_attempt",r,r,r)
if(c!==d){e.textContent="Passwords do not match"
e.style.display="block"
return}g.disabled=!0
s=v.G.document.querySelector('meta[name="api-url"]')
if(s==null)s=A.aZ(s)
new A.bB(s.content,new A.aD(A.f1(0,0,!1),0,!1),A.dB(r,t.v)).aR("/auth/register",A.ab(["name",a,"email",b,"password",c,"password_confirmation",d],t.N,t.z)).af(new A.pk(f,e,g),t.b).bV(new A.pl(e,g))},
ml:function ml(a,b){this.a=a
this.b=b},
px:function px(a){this.a=a},
py:function py(a){this.a=a},
oY:function oY(a){this.a=a},
p7:function p7(a,b){this.a=a
this.b=b},
p8:function p8(a,b){this.a=a
this.b=b},
p9:function p9(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
pa:function pa(a,b){this.a=a
this.b=b},
pb:function pb(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
pc:function pc(a,b){this.a=a
this.b=b},
pd:function pd(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
pg:function pg(a,b,c){this.a=a
this.b=b
this.c=c},
ph:function ph(a,b){this.a=a
this.b=b},
pi:function pi(a,b){this.a=a
this.b=b},
pj:function pj(a,b){this.a=a
this.b=b},
pk:function pk(a,b,c){this.a=a
this.b=b
this.c=c},
pl:function pl(a,b){this.a=a
this.b=b},
w(a,b,c,d){var s=A.yz(new A.o0(c),t.m)
s=s==null?null:A.a0(s)
if(s!=null)a.addEventListener(b,s,!1)
return new A.eb(a,b,s,!1)},
yz(a,b){var s=$.A
if(s===B.j)return a
return s.jx(a,b)},
qe:function qe(a,b){this.a=a
this.$ti=b},
eb:function eb(a,b,c,d){var _=this
_.b=a
_.c=b
_.d=c
_.e=d},
o0:function o0(a){this.a=a},
pZ(){var s=0,r=A.r(t.H)
var $async$pZ=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:s=2
return A.k(A.pE(new A.q_(),new A.q0()),$async$pZ)
case 2:return A.p(null,r)}})
return A.q($async$pZ,r)},
q0:function q0(){},
q_:function q_(){},
zb(a){if(typeof dartPrint=="function"){dartPrint(a)
return}if(typeof console=="object"&&typeof console.log!="undefined"){console.log(a)
return}if(typeof print=="function"){print(a)
return}throw"Unable to print message: "+String(a)},
w6(a,b,c,d,e,f){var s=a[b]()
return s},
wM(){var s=$.C
return s==null?$.C=new A.Q(A.e([],t.a)):s},
uz(a,b){return new A.bR(A.zc(a,b),t.bO)},
zc(a,b){return function(){var s=a,r=b
var q=0,p=2,o=[],n,m,l,k
return function $async$uz(c,d,e){if(d===1){o.push(e)
q=p}for(;;)switch(q){case 0:k=A.aq(s,"Element")
if(k)n=s.querySelectorAll(r)
else{k=A.aq(s,"Document")
if(k)n=s.querySelectorAll(r)
else{k=A.aq(s,"DocumentFragment")
if(k)n=s.querySelectorAll(r)
else{q=1
break}}}m=0
case 3:if(!(m<n.length)){q=5
break}l=n.item(m)
q=l!=null?6:7
break
case 6:q=8
return c.b=l,1
case 8:case 7:case 4:++m
q=3
break
case 5:case 1:return 0
case 2:return c.c=o.at(-1),3}}}},
cM(a){var s=A.au(a,"&","&amp;")
s=A.au(s,"<","&lt;")
s=A.au(s,">","&gt;")
s=A.au(s,'"',"&quot;")
return A.au(s,"'","&#39;")}},B={}
var w=[A,J,B]
var $={}
A.eN.prototype={
sjL(a){var s,r,q,p,o=this
if(J.B(a,o.c))return
if(a==null){o.cq()
o.c=null
return}s=o.a.$0()
if(a.fc(s)){o.cq()
o.c=a
return}if(o.b==null)o.b=A.aX(a.d4(s),o.gcT())
else{r=o.c
q=r.a
p=a.a
if(q<=p)r=q===p&&r.b>a.b
else r=!0
if(r){o.cq()
o.b=A.aX(a.d4(s),o.gcT())}}o.c=a},
cq(){var s=this.b
if(s!=null)s.a6()
this.b=null},
ja(){var s=this,r=s.a.$0(),q=s.c
q.toString
if(!r.fc(q)){s.b=null
q=s.d
if(q!=null)q.$0()}else s.b=A.aX(q.d4(r),s.gcT())}}
A.i2.prototype={
b2(){var s=0,r=A.r(t.H),q=this
var $async$b2=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:s=2
return A.k(q.a.$0(),$async$b2)
case 2:s=3
return A.k(q.b.$0(),$async$b2)
case 3:return A.p(null,r)}})
return A.q($async$b2,r)},
kB(){return A.w_(new A.i6(this),new A.i7(this))},
iM(){return A.vY(new A.i3(this))},
ek(){return A.vZ(new A.i4(this),new A.i5(this))}}
A.i6.prototype={
$0(){var s=0,r=A.r(t.m),q,p=this,o
var $async$$0=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:o=p.a
s=3
return A.k(o.b2(),$async$$0)
case 3:q=o.ek()
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$$0,r)},
$S:73}
A.i7.prototype={
$1(a){return this.fJ(a)},
$0(){return this.$1(null)},
fJ(a){var s=0,r=A.r(t.m),q,p=this,o
var $async$$1=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:o=p.a
s=3
return A.k(o.a.$1(a),$async$$1)
case 3:q=o.iM()
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$$1,r)},
$S:30}
A.i3.prototype={
$1(a){return this.fI(a)},
$0(){return this.$1(null)},
fI(a){var s=0,r=A.r(t.m),q,p=this,o
var $async$$1=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:o=p.a
s=3
return A.k(o.b.$0(),$async$$1)
case 3:q=o.ek()
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$$1,r)},
$S:30}
A.i4.prototype={
$1(a){var s,r,q,p=$.ak().ga1(),o=p.a,n=a.hostElement
n.toString
s=a.viewConstraints
r=$.u7
$.u7=r+1
q=new A.hd(r,o,A.rM(n),A.rJ(n))
q.dE(r,o,n,s)
p.fq(q,a)
return r},
$S:66}
A.i5.prototype={
$1(a){return $.ak().ga1().f2(a)},
$S:20}
A.i9.prototype={}
A.p4.prototype={
$1(a){var s=A.aQ().b
s=s==null?null:s.canvasKitBaseUrl
return(s==null?"https://www.gstatic.com/flutter-canvaskit/c416acfeb8126e097f758c664aaa3da929e27da0/":s)+a},
$S:13}
A.ne.prototype={
iX(){var s,r,q,p,o,n,m=this,l=m.r
if(l!=null){l.delete()
m.r=null
l=m.w
if(l!=null)l.delete()
m.w=null}m.r=$.aw.ab().TypefaceFontProvider.Make()
l=$.aw.ab().FontCollection.Make()
m.w=l
l.enableFontFallback()
m.w.setDefaultFontManager(m.r)
l=m.f
l.q(0)
for(s=m.d,r=s.length,q=v.G,p=0;p<s.length;s.length===r||(0,A.D)(s),++p){o=s[p]
n=o.a
m.r.registerFont(o.b,n)
J.cv(l.aI(n,new A.nf()),new q.window.flutterCanvasKit.Font(o.c))}for(s=m.e,p=0;!1;++p){o=s[p]
r=o.a
m.r.registerFont(o.b,r)
J.cv(l.aI(r,new A.ng()),new q.window.flutterCanvasKit.Font(o.c))}},
al(a){return this.ko(a)},
ko(a9){var s=0,r=A.r(t.x),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8
var $async$al=A.t(function(b0,b1){if(b0===1)return A.o(b1,r)
for(;;)switch(s){case 0:a7=A.e([],t.gp)
for(o=a9.a,n=o.length,m=!1,l=0;l<o.length;o.length===n||(0,A.D)(o),++l){k=o[l]
j=k.a
if(j==="Roboto")m=!0
for(i=k.b,h=i.length,g=0;g<i.length;i.length===h||(0,A.D)(i),++g){f=i[g]
e=$.hF
d=f.a
a7.push(p.aW(d,e.cj(d),j))}}if(!m)a7.push(p.aW("Roboto",$.vk(),"Roboto"))
c=A.y(t.N,t.d)
b=A.e([],t.do)
a8=J
s=3
return A.k(A.ql(a7,t._),$async$al)
case 3:o=a8.T(b1)
case 4:if(!o.m()){s=5
break}n=o.gn()
j=n.b
i=n.a
if(j!=null)b.push(new A.R(i,j))
else{n=n.c
n.toString
c.j(0,i,n)}s=4
break
case 5:o=$.eM().b5()
s=6
return A.k(o,$async$al)
case 6:a=A.e([],t.s)
for(o=b.length,n=t.k,j=$.aw.a,i=p.d,h=v.G,e=t.t,l=0;l<b.length;b.length===o||(0,A.D)(b),++l){d=b[l]
a0=d.a
a1=null
a2=d.b
a1=a2
a3=J.qa(a1.a)
d=$.aw.b
if(d===$.aw)A.av(A.qp(j))
d=d.Typeface.MakeFreeTypeFaceFromData(n.a(B.m.gaO(a3)))
a4=a1.c
if(d!=null){a.push(a0)
a5=new h.window.flutterCanvasKit.Font(d)
a6=A.mA(A.e([0],e))
a5.getGlyphBounds(a6,null,null)
i.push(new A.cg(a4,a3,d))}else{d=$.b0()
a6=a1.b
d.$1("Failed to load font "+a4+" at "+a6)
$.b0().$1("Verify that "+a6+" contains a valid font.")
c.j(0,a0,new A.dm())}}p.kK()
q=new A.da()
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$al,r)},
kK(){var s,r,q,p,o,n,m=new A.nh()
for(s=this.c,r=s.length,q=this.d,p=0;p<s.length;s.length===r||(0,A.D)(s),++p){o=s[p]
n=m.$3(o.a,o.b,o.c)
if(n!=null)q.push(n)}B.b.q(s)
this.iX()},
aW(a,b,c){return this.hN(a,b,c)},
hN(a,b,c){var s=0,r=A.r(t._),q,p=2,o=[],n=this,m,l,k,j,i
var $async$aW=A.t(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:j=null
p=4
s=7
return A.k(A.hK(b),$async$aW)
case 7:m=e
if(!m.gd8()){$.b0().$1("Font family "+c+" not found (404) at "+b)
q=new A.c4(a,null,new A.fg())
s=1
break}s=8
return A.k(A.vO(m.gfl().a),$async$aW)
case 8:j=e
p=2
s=6
break
case 4:p=3
i=o.pop()
l=A.N(i)
$.b0().$1("Failed to load font "+c+" at "+b)
$.b0().$1(J.b2(l))
q=new A.c4(a,null,new A.dl())
s=1
break
s=6
break
case 3:s=2
break
case 6:n.a.A(0,c)
q=new A.c4(a,new A.dY(j,b,c),null)
s=1
break
case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$aW,r)},
q(a){}}
A.nf.prototype={
$0(){return A.e([],t.O)},
$S:26}
A.ng.prototype={
$0(){return A.e([],t.O)},
$S:26}
A.nh.prototype={
$3(a,b,c){var s=J.qa(a),r=$.aw.ab().Typeface.MakeFreeTypeFaceFromData(t.k.a(B.m.gaO(s)))
if(r!=null)return A.wD(s,c,r)
else{$.b0().$1("Failed to load font "+c+" at "+b)
$.b0().$1("Verify that "+b+" contains a valid font.")
return null}},
$S:94}
A.cg.prototype={}
A.dY.prototype={}
A.c4.prototype={}
A.iv.prototype={}
A.ik.prototype={
gi_(){var s,r,q,p=this.f
if(p===$){if(A.aQ().geU()===B.Y)s=new A.nI()
else{r=t.N
q=t.ew
s=new A.ne(A.dz(r),A.e([],t.d6),A.e([],q),A.e([],q),A.y(r,t.ex))}this.f!==$&&A.a3()
p=this.f=s}return p},
b5(){var s=0,r=A.r(t.H),q,p=this,o
var $async$b5=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:o=p.e
q=o==null?p.e=new A.io(p).$0():o
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$b5,r)}}
A.il.prototype={
$1(a){var s=new A.cz(A.an(v.G.document,"flt-canvas-container"),a,new A.aA(new A.F($.A,t.D),t.h))
s.dD(a)
return s},
$S:111}
A.im.prototype={
$1(a){var s=new A.cy(a,new A.aA(new A.F($.A,t.D),t.h))
s.dD(a)
return s},
$S:65}
A.io.prototype={
$0(){var s=0,r=A.r(t.b),q=this,p,o,n
var $async$$0=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:o=v.G
s=o.window.flutterCanvasKit!=null?2:4
break
case 2:o=o.window.flutterCanvasKit
o.toString
$.aw.b=o
s=3
break
case 4:s=o.window.flutterCanvasKitLoaded!=null?5:7
break
case 5:o=o.window.flutterCanvasKitLoaded
o.toString
n=$.aw
s=8
return A.k(A.bV(o,t.m),$async$$0)
case 8:n.b=b
s=6
break
case 7:n=$.aw
s=9
return A.k(A.hI(),$async$$0)
case 9:n.b=b
o.window.flutterCanvasKit=$.aw.ab()
case 6:case 3:o=q.a
p=A.vz()
o.a=p
p.eZ()
$.vy.b=o
o=A.wZ(o.h6(),t.H)
s=10
return A.k(o,$async$$0)
case 10:return A.p(null,r)}})
return A.q($async$$0,r)},
$S:29}
A.eV.prototype={
dD(a){var s=this
s.r=s.a.eN(B.R,s.gfg())
s.cH()
s.cF()},
gdC(){var s=A.aQ().b
s=s==null?null:s.canvasKitForceCpuOnly
if(s==null?!1:s){this.d="canvasKitForceCpuOnly is set to true"
return!1}s=$.p2
if((s==null?$.p2=A.u_():s)===-1){this.d="webGLVersion is -1"
return!1}if(this.e)return!1
return!0},
gih(){$===$&&A.a8()
return $},
cF(){var s=0,r=A.r(t.H),q=this
var $async$cF=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:q.dW()
q.w.bW()
return A.p(null,r)}})
return A.q($async$cF,r)},
kt(){var s=this
s.gih().bW()
s.dj(s.a.eN(B.R,s.gfg()))},
iV(){var s,r,q,p,o=this
if(o.gdC())try{r=o.c
if(r!=null)r.dispose()
r=$.aw.ab()
q=o.y
q.toString
q=A.um(r,"MakeOnScreenGLSurface",[q,1,1,v.G.window.flutterCanvasKit.ColorSpace.SRGB,0,0])
o.c=q
if(q==null)A.av(A.ag("Failed to initialize CanvasKit SkSurface."))}catch(p){s=A.N(p)
o.e=!0
o.d="failed to create GrContext. Error: "+A.a(s)
o.em()}else o.em()},
hJ(){var s=this,r=$.p2
if(r==null)r=$.p2=A.u_()
s.f=s.e5({antialias:0,majorVersion:r})
r=$.aw.ab().MakeGrContext(s.f)
s.y=r
if(r==null){s.e=!0
s.d="failed to create GrContext."}},
dW(){if(this.gdC())this.hJ()
this.iV()},
em(){var s,r=this
if(!$.rG){$.rG=!0
$.b0().$1("WARNING: Falling back to CPU-only rendering. Reason: "+A.a(r.d))}s=r.c
if(s!=null)s.dispose()
r.c=r.dX()},
dj(a){return this.kI(a)},
kI(a){var s=0,r=A.r(t.H),q=this,p
var $async$dj=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:p=q.c
if(p!=null)p.dispose()
q.y=q.c=null
q.r=a
q.cH()
q.dW()
return A.p(null,r)}})
return A.q($async$dj,r)}}
A.cy.prototype={
e5(a){var s=$.aw.ab(),r=this.r
r===$&&A.a8()
return J.a9(s.GetWebGLContext(r,a))},
dX(){var s=$.aw.ab(),r=this.r
r===$&&A.a8()
return s.MakeSWCanvasSurface(r)},
cH(){},
$iqt:1}
A.cz.prototype={
e5(a){var s=$.aw.ab(),r=this.r
r===$&&A.a8()
return J.a9(s.GetWebGLContext(r,a))},
dX(){var s=$.aw.ab(),r=this.r
r===$&&A.a8()
return s.MakeSWCanvasSurface(r)},
cH(){var s=this.r
s===$&&A.a8()
this.Q.appendChild(s)},
$iqu:1}
A.dd.prototype={
eN(a,b){var s=this.dV(a),r=A.at(new A.ip(this,b,s))
this.a.j(0,s,r)
s.addEventListener("webglcontextlost",r)
return s}}
A.ip.prototype={
$1(a){var s,r,q
this.b.$0()
s=this.a
r=this.c
q=s.a.t(0,r)
if(q!=null)r.removeEventListener("webglcontextlost",q)
s.f1(r)},
$S:0}
A.cb.prototype={
dV(a){return new v.G.OffscreenCanvas(a.a,a.b)},
f1(a){}}
A.cd.prototype={
dV(a){var s,r,q,p=A.uo(null,null),o=a.a
p.width=o
s=a.b
p.height=s
r=$.aS().gZ()
q=p.style
A.z(q,"width",A.a(o/r)+"px")
A.z(q,"height",A.a(s/r)+"px")
A.z(q,"position","absolute")
return p},
f1(a){a.remove()}}
A.eZ.prototype={
l(a){return A.fo(this.a,"[","]")}}
A.f4.prototype={}
A.mv.prototype={
d3(a){return this.b.aI(a,new A.mw(this,a))},
eZ(){return this.a.f_()}}
A.mw.prototype={
$0(){var s=this.b,r=A.an(v.G.document,"flt-scene")
s.ga_().dz(r)
return new A.ca(s,new A.fR(),new A.f_(),r)},
$S:83}
A.ca.prototype={}
A.mB.prototype={
d3(a){return this.c.aI(a,new A.mC(this,a))},
eZ(){return this.a.f_()}}
A.mC.prototype={
$0(){return A.wo(this.b,this.a)},
$S:84}
A.cc.prototype={}
A.n0.prototype={}
A.cT.prototype={}
A.fR.prototype={}
A.dX.prototype={
f_(){var s=this.b.$1(this.a)
this.c.push(s)
return s}}
A.fD.prototype={}
A.fF.prototype={}
A.nl.prototype={}
A.bY.prototype={
X(){return"CanvasKitVariant."+this.b}}
A.lF.prototype={
geU(){var s=this.b,r=s==null?null:s.canvasKitVariant
return A.vR(B.bs,r==null?"auto":r)},
gff(){var s=this.b
return s==null?null:s.nonce}}
A.fa.prototype={
gjT(){var s,r=v.G,q=r.window,p=q.devicePixelRatio
if(p===0)p=1
r=r.window.visualViewport
s=r==null?null:r.scale
r=p*(s==null?1:s)
return r},
gZ(){var s,r=v.G,q=r.window.devicePixelRatio
if(q===0)q=1
r=r.window.visualViewport
s=r==null?null:r.scale
return q*(s==null?1:s)}}
A.j5.prototype={
$1(a){return this.a.warn(a)},
$S:85}
A.j8.prototype={
$1(a){a.toString
return A.aP(a)},
$S:89}
A.q7.prototype={
$1(a){a.toString
return A.aZ(a)},
$S:19}
A.fk.prototype={
gh0(){return this.b.status},
gd8(){var s=this.b,r=s.status>=200&&s.status<300,q=s.status,p=s.status,o=s.status>307&&s.status<400
return r||q===0||p===304||o},
gfl(){var s=this
if(!s.gd8())throw A.b(new A.lN(s.a,s.gh0()))
return new A.lO(s.b)},
$irS:1}
A.lO.prototype={
c9(a){var s=0,r=A.r(t.H),q=this,p,o,n,m
var $async$c9=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:m=q.a.body.getReader()
p=t.bm
case 2:s=4
return A.k(A.wY(m),$async$c9)
case 4:o=c
if(o.done){s=3
break}n=o.value
n.toString
a.$1(p.a(n))
s=2
break
case 3:return A.p(null,r)}})
return A.q($async$c9,r)}}
A.lN.prototype={
l(a){return'Flutter Web engine failed to fetch "'+this.a+'". HTTP request succeeded, but the server responded with HTTP status '+this.b+"."}}
A.lM.prototype={
l(a){return'Flutter Web engine failed to complete HTTP request to fetch "'+this.a+'": '+A.a(this.b)}}
A.j9.prototype={
$1(a){a.toString
return t.k.a(a)},
$S:103}
A.nZ.prototype={
$1(a){a.toString
return A.aZ(a)},
$S:19}
A.j6.prototype={
$1(a){a.toString
return A.aZ(a)},
$S:19}
A.f6.prototype={}
A.dg.prototype={}
A.pH.prototype={
$2(a,b){this.a.$2(B.b.eV(a,t.m),b)},
$S:109}
A.pB.prototype={
$1(a){var s=A.qG(a)
if(B.ci.E(0,B.b.gaH(s.gfk())))return s.l(0)
v.G.window.console.error("URL rejected by TrustedTypes policy flutter-engine: "+a+"(download prevented)")
return null},
$S:114}
A.cj.prototype={
m(){var s=++this.b,r=this.a
if(s>r.length)throw A.b(A.b7("Iterator out of bounds"))
return s<r.length},
gn(){return this.$ti.c.a(this.a.item(this.b))}}
A.e9.prototype={
gu(a){return new A.cj(this.a,this.$ti.i("cj<1>"))},
gk(a){return J.a9(this.a.length)}}
A.cE.prototype={}
A.c5.prototype={}
A.dn.prototype={}
A.pK.prototype={
$1(a){if(a.length!==1)throw A.b(A.bX(u.T))
this.a.a=B.b.gY(a)},
$S:44}
A.pL.prototype={
$1(a){return this.a.A(0,a)},
$S:45}
A.pM.prototype={
$1(a){var s,r
t.P.a(a)
s=A.aP(a.h(0,"family"))
r=J.qb(t.j.a(a.h(0,"fonts")),new A.pJ(),t.c2)
r=A.P(r,r.$ti.i("ac.E"))
return new A.c5(s,r)},
$S:59}
A.pJ.prototype={
$1(a){var s,r,q,p=t.N,o=A.y(p,p)
for(p=t.P.a(a).ga9(),p=p.gu(p),s=null;p.m();){r=p.gn()
q=r.a
r=r.b
if(q==="asset"){A.aP(r)
s=r}else o.j(0,q,A.a(r))}if(s==null)throw A.b(A.bX("Invalid Font manifest, missing 'asset' key on font."))
return new A.cE(s,o)},
$S:61}
A.ay.prototype={}
A.fg.prototype={}
A.dl.prototype={}
A.dm.prototype={}
A.da.prototype={}
A.c1.prototype={
X(){return"DebugEngineInitializationState."+this.b}}
A.pV.prototype={
$2(a,b){var s,r
for(s=$.bU.length,r=0;r<$.bU.length;$.bU.length===s||(0,A.D)($.bU),++r)$.bU[r].$0()
return A.qk(new A.bK(),t.cJ)},
$S:63}
A.pW.prototype={
$0(){var s=0,r=A.r(t.H),q
var $async$$0=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:q=$.eM().b5()
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$$0,r)},
$S:5}
A.lE.prototype={
$1(a){return this.a.$1(a)},
$S:20}
A.lG.prototype={
$1(a){return A.qc(this.a.$1(a))},
$0(){return this.$1(null)},
$S:38}
A.lH.prototype={
$0(){return A.qc(this.a.$0())},
$S:69}
A.lD.prototype={
$1(a){return A.qc(this.a.$1(a))},
$0(){return this.$1(null)},
$S:38}
A.iG.prototype={
$2(a,b){this.a.bw(new A.iE(a),new A.iF(b),t.b)},
$S:71}
A.iE.prototype={
$1(a){var s=this.a
s.call(s,a)},
$S:72}
A.iF.prototype={
$2(a,b){var s,r,q,p=v.G.Error
p.toString
t.L.a(p)
s=A.a(a)+"\n"
r=b.l(0)
if(!B.a.F(r,"\n"))s+="\nDart stack trace:\n"+r
q=this.a
q.call(q,A.yG(p,[s]))},
$S:25}
A.pp.prototype={
$1(a){return a.a.altKey},
$S:7}
A.pq.prototype={
$1(a){return a.a.altKey},
$S:7}
A.pr.prototype={
$1(a){return a.a.ctrlKey},
$S:7}
A.ps.prototype={
$1(a){return a.a.ctrlKey},
$S:7}
A.pt.prototype={
$1(a){return a.gbB()},
$S:7}
A.pu.prototype={
$1(a){return a.gbB()},
$S:7}
A.pv.prototype={
$1(a){return a.a.metaKey},
$S:7}
A.pw.prototype={
$1(a){return a.a.metaKey},
$S:7}
A.p3.prototype={
$0(){var s=this.a,r=s.a
return r==null?s.a=this.b.$0():r},
$S(){return this.c.i("0()")}}
A.ft.prototype={
hd(){var s=this
s.dG("keydown",new A.m3(s))
s.dG("keyup",new A.m4(s))},
gcA(){var s,r,q,p=this,o=p.a
if(o===$){s=$.S().ga0()
r=t.S
q=s===B.r||s===B.o
s=A.w9(s)
p.a!==$&&A.a3()
o=p.a=new A.m7(p.giy(),q,s,A.y(r,r),A.y(r,t.ge))}return o},
dG(a,b){var s=A.a0(new A.m5(b))
this.b.j(0,a,s)
v.G.window.addEventListener(a,s,!0)},
iz(a){var s={}
s.a=null
$.ak().kk(a,new A.m6(s))
s=s.a
s.toString
return s}}
A.m3.prototype={
$1(a){var s
this.a.gcA().f5(new A.b4(a))
s=$.fP
if(s!=null)s.f6(a)},
$S:0}
A.m4.prototype={
$1(a){var s
this.a.gcA().f5(new A.b4(a))
s=$.fP
if(s!=null)s.f6(a)},
$S:0}
A.m5.prototype={
$1(a){var s=$.a5
if((s==null?$.a5=A.b3():s).di(a))this.a.$1(a)},
$S:0}
A.m6.prototype={
$1(a){this.a.a=!1},
$S:10}
A.b4.prototype={
gbB(){var s=this.a.shiftKey
return s==null?!1:s}}
A.m7.prototype={
ev(a,b,c){var s,r={}
r.a=!1
s=t.H
A.qj(a,null,s).af(new A.md(r,this,c,b),s)
return new A.me(r)},
j4(a,b,c){var s,r,q,p=this
if(!(p.b&&B.b.bS($.v4(),p.f.gjA())))return
s=p.ev(B.a1,new A.mf(c,a,b),new A.mg(p,a))
r=p.r
q=r.t(0,a)
if(q!=null)q.$0()
r.j(0,a,s)},
i6(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e=a.a,d=e.timeStamp
d.toString
s=A.qT(d)
d=e.key
d.toString
r=e.code
r.toString
q=A.w8(r)
p=!(d.length>1&&d.charCodeAt(0)<127&&d.charCodeAt(1)<127)
o=A.xH(new A.m9(g,d,a,p,q),t.S)
if(e.type!=="keydown")if(g.b){r=e.code
r.toString
r=r==="CapsLock"
n=r}else n=!1
else n=!0
if(g.b){r=e.code
r.toString
r=r==="CapsLock"}else r=!1
if(r){g.ev(B.A,new A.ma(s,q,o),new A.mb(g,q))
m=B.n}else if(n){r=g.f
if(r.h(0,q)!=null){l=e.repeat
if(l===!0)m=B.aT
else{l=g.d
l.toString
k=r.h(0,q)
k.toString
l.$1(new A.az(B.l,q,k,f,!0))
r.t(0,q)
m=B.n}}else m=B.n}else{if(g.f.h(0,q)==null){e.preventDefault()
return}m=B.l}r=g.f
j=r.h(0,q)
i=f
switch(m.a){case 0:i=o.$0()
break
case 1:break
case 2:i=j
break}l=i==null
if(l)r.t(0,q)
else r.j(0,q,i)
$.v7().H(0,new A.mc(g,o,a,s))
if(p)if(!l)g.j4(q,o.$0(),s)
else{r=g.r.t(0,q)
if(r!=null)r.$0()}if(p)h=d
else h=f
d=j==null?o.$0():j
r=m===B.l?f:h
if(g.d.$1(new A.az(m,q,d,r,!1)))e.preventDefault()},
f5(a){var s=this,r={},q=a.a
if(q.key==null||q.code==null)return
r.a=!1
s.d=new A.mh(r,s)
try{s.i6(a)}finally{if(!r.a)s.d.$1(B.aS)
s.d=null}},
bQ(a,b,c,d,e){var s,r=this,q=r.f,p=q.I(a),o=q.I(b),n=p||o,m=d===B.n&&!n,l=d===B.l&&n
if(m){A.qT(e)
r.a.$1(new A.az(B.n,a,c,null,!0))
q.j(0,a,c)}if(l&&p){s=q.h(0,a)
s.toString
r.eC(e,a,s)}if(l&&o){q=q.h(0,b)
q.toString
r.eC(e,b,q)}},
eC(a,b,c){A.qT(a)
this.a.$1(new A.az(B.l,b,c,null,!0))
this.f.t(0,b)}}
A.md.prototype={
$1(a){var s=this,r=s.a.a
if(!r){s.c.$0()
s.b.a.$1(s.d.$0())}},
$S:86}
A.me.prototype={
$0(){this.a.a=!0},
$S:1}
A.mf.prototype={
$0(){return new A.az(B.l,this.b,this.c,null,!0)},
$S:28}
A.mg.prototype={
$0(){this.a.f.t(0,this.b)},
$S:1}
A.m9.prototype={
$0(){var s,r,q,p,o,n,m=this,l=m.b,k=B.bC.h(0,l)
if(k!=null)return k
s=m.c
r=s.a
if(B.a8.I(r.key)){l=r.key
l.toString
l=B.a8.h(0,l)
q=l==null?null:l[J.a9(r.location)]
q.toString
return q}if(m.d){p=m.a.c.fS(r.code,r.key,J.a9(r.keyCode))
if(p!=null)return p}if(l==="Dead"){l=r.altKey
o=r.ctrlKey
n=s.gbB()
r=r.metaKey
l=l?1073741824:0
s=o?268435456:0
o=n?536870912:0
r=r?2147483648:0
return m.e+(l+s+o+r)+98784247808}return B.a.gD(l)+98784247808},
$S:91}
A.ma.prototype={
$0(){return new A.az(B.l,this.b,this.c.$0(),null,!0)},
$S:28}
A.mb.prototype={
$0(){this.a.f.t(0,this.b)},
$S:1}
A.mc.prototype={
$2(a,b){var s,r,q=this
if(J.B(q.b.$0(),a))return
s=q.a
r=s.f
if(r.jB(a)&&!b.$1(q.c))r.dl(0,new A.m8(s,a,q.d))},
$S:92}
A.m8.prototype={
$2(a,b){var s=this.b
if(b!==s)return!1
this.a.d.$1(new A.az(B.l,a,s,null,!0))
return!0},
$S:43}
A.mh.prototype={
$1(a){this.a.a=!0
return this.b.a.$1(a)},
$S:27}
A.f_.prototype={}
A.fb.prototype={
ha(){var s,r,q,p,o,n,m=this,l=$.rp()
l.cX("(prefers-color-scheme: dark)",m.gjh())
l.cX("(prefers-reduced-motion: reduce)",m.gjj())
l.cX("(forced-colors: active)",m.gjc())
m.hp()
m.hn()
$.bU.push(m.gbZ())
l=m.gdJ()
s=m.gew()
r=l.b
if(r.length===0){q=v.G
q.window.addEventListener("focus",l.ge1())
q.window.addEventListener("blur",l.gdK())
q.document.addEventListener("visibilitychange",l.geJ())
q=l.d
p=l.c
o=p.d
n=l.giE()
q.push(new A.Y(o,A.i(o).i("Y<1>")).ak(n))
p=p.e
q.push(new A.Y(p,A.i(p).i("Y<1>")).ak(n))}r.push(s)
s.$1(l.a)
l=m.gcW()
s=v.G
r=s.document.body
if(r!=null)r.addEventListener("keydown",l.ge9())
r=s.document.body
if(r!=null)r.addEventListener("keyup",l.gea())
r=l.a.d
l.e=new A.Y(r,A.i(r).i("Y<1>")).ak(l.gic())
s=s.document.body
if(s!=null){l=$.a5
s.prepend((l==null?$.a5=A.b3():l).d.a.geM())}l=m.ga1().e
m.a=new A.Y(l,A.i(l).i("Y<1>")).ak(new A.jg(m))
m.ho()},
R(){var s=this,r=$.rp(),q=r.a,p=A.i(q).i("ah<1>"),o=A.P(new A.ah(q,p),p.i("d.E"))
B.b.H(o,r.ghi())
r=s.k4
if(r!=null)r.disconnect()
s.k4=null
r=s.ok
if(r!=null)r.remove()
s.ok=null
r=s.k1
if(r!=null)r.b.removeEventListener(r.a,r.c)
s.k1=null
r=s.gdJ()
q=r.b
B.b.t(q,s.gew())
if(q.length===0)r.jM()
r=s.gcW()
q=v.G
p=q.document.body
if(p!=null)p.removeEventListener("keydown",r.ge9())
q=q.document.body
if(q!=null)q.removeEventListener("keyup",r.gea())
r=r.e
if(r!=null)r.a6()
r=$.a5;(r==null?$.a5=A.b3():r).d.a.geM().remove()
r=s.a
r===$&&A.a8()
r.a6()
r=s.ga1()
q=r.b
p=A.i(q).i("ah<1>")
q=A.P(new A.ah(q,p),p.i("d.E"))
B.b.H(q,r.gjV())
r.d.B()
r.e.B()},
ga1(){var s,r=this.r
if(r===$){s=t.S
r=this.r=new A.ff(this,A.y(s,t.U),A.y(s,t.m),A.dU(!0,s),A.dU(!0,s))}return r},
gdJ(){var s,r,q,p=this,o=p.w
if(o===$){s=p.ga1()
r=A.e([],t.au)
q=A.e([],t.bx)
p.w!==$&&A.a3()
o=p.w=new A.h8(s,r,B.x,q)}return o},
df(){},
gcW(){var s,r=this,q=r.z
if(q===$){s=r.ga1()
r.z!==$&&A.a3()
q=r.z=new A.h0(s,r.gkl(),B.al)}return q},
km(a){A.eJ(null,null,a)},
kk(a,b){b.$1(!1)},
c2(a,b,c){var s
if(a==="dev.flutter/channel-buffers")try{s=$.rm()
b.toString
s.ke(b)}finally{c.$1(null)}else $.rm().kD(a,b,c)},
hn(){var s=this
if(s.k1!=null)return
s.c=s.c.eY(A.qd())
s.k1=A.rL(v.G.window,"languagechange",A.at(new A.jc(s)))},
jl(a){var s=this.c
if(s.e!==a){this.c=s.jt(a)
return!0}return!1},
jf(a){var s=this.c
if(s.x!=a){this.c=s.jr(a)
return!0}return!1},
je(a){var s=this.c
if(s.y!=a){this.c=s.jq(a)
return!0}return!1},
jm(a){var s=this.c
if(s.z!=a){this.c=s.ju(a)
return!0}return!1},
jg(a){var s=this.c
if(s.Q!=a){this.c=s.js(a)
return!0}return!1},
hp(){var s,r,q=this,p="9999px",o=v.G,n=A.an(o.document,"p")
q.ok=n
n.textContent="flutter typography measurement"
n=q.ok
n.toString
s=A.a7("true")
s.toString
n.setAttribute("aria-hidden",s)
s=q.ok.style
A.z(s,"position","fixed")
A.z(s,"bottom","100%")
A.z(s,"visibility","hidden")
A.z(s,"opacity","0")
A.z(s,"pointer-events","none")
A.z(s,"width","auto")
A.z(s,"height","auto")
A.z(s,"white-space","nowrap")
A.z(s,"line-height",p)
A.z(s,"letter-spacing",p)
A.z(s,"word-spacing",p)
A.z(s,"margin","0px 0px 9999px 0px")
o=o.document.body
o.toString
s=q.ok
s.toString
o.append(s)
s=q.ok
s.toString
s=A.r9(s)
r=s==null?null:s
o=A.up(new A.je(q,9999/(r==null?16:r)))
q.k4=o
n=q.ok
n.toString
o.observe(n)},
j_(a){this.c2("flutter/lifecycle",J.ru(B.m.gaO(B.F.b3(a.X()))),new A.jf())},
ji(a){var s=null,r=a?B.ar:B.S,q=this.c
if(q.d!==r){this.c=q.jH(r)
A.bA(s,s)
A.bA(s,s)}},
jd(a){var s,r,q=null
$.rN=a
s=this.c
r=s.a
if((r.a&32)!==0!==a){this.c=s.d1(r.jG(a))
A.bA(q,q)
A.bA(q,q)}},
jk(a){var s=null,r=this.c,q=r.a
if((q.a&16)!==0!==a){this.c=r.d1(q.jJ(a,a))
A.bA(s,s)
A.bA(s,s)}},
ho(){var s=A.at(new A.jd(this))
v.G.document.addEventListener("click",s,!0)},
hW(a){var s,r,q=a.target
while(q!=null){s=A.aq(q,"Element")
if(s){r=q.getAttribute("id")
if(r!=null&&B.a.F(r,"flt-semantic-node-"))if(this.ec(q))if(A.cf(B.a.ai(r,18),null)!=null)return new A.mx(q)}q=q.parentNode}return null},
hV(a){var s,r=a.tabIndex
if(r!=null&&r>=0)return a
this.eB(a)
s=a.querySelector('[tabindex]:not([tabindex="-1"])')
if(s!=null)return s
return this.hU(a)},
eB(a){var s,r,q,p=a.getAttribute("id")
if(p==null||!B.a.F(p,"flt-semantic-node-"))return!1
s=A.cf(B.a.ai(p,18),null)
if(s==null)return!1
r=t.c3.a($.ak().ga1().b.h(0,0))
q=r==null?null:r.gdv().e
if(q==null)return!1
q.h(0,s)
return!1},
hU(a){var s,r,q=a.querySelectorAll('[id^="flt-semantic-node-"]')
for(s=new A.cj(q,t.cl);s.m();){r=A.aZ(q.item(s.b))
this.eB(r)}return null},
il(a){var s,r,q=A.aq(a,"MouseEvent")
if(!q)return!1
s=a.clientX
r=a.clientY
if(s<=2&&r<=2&&s>=0&&r>=0)return!0
if(this.ik(a,s,r))return!0
return!1},
ik(a,b,c){var s
if(b!==B.c.ae(b)||c!==B.c.ae(c))return!1
s=a.target
if(s==null)return!1
return this.ec(s)},
ec(a){var s=a.getAttribute("role"),r=a.tagName.toLowerCase()
return r==="button"||s==="button"||r==="a"||s==="link"||s==="tab"}}
A.jg.prototype={
$1(a){this.a.df()},
$S:8}
A.jc.prototype={
$1(a){var s=this.a
s.c=s.c.eY(A.qd())
A.bA(null,null)},
$S:0}
A.je.prototype={
$2(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e=A.us(),d=this.a,c=d.ok
c.toString
s=v.G
r=A.hL(A.dh(s.window,c).getPropertyValue("line-height"))
if(r==null)r=f
c=d.ok
c.toString
q=A.r9(c)
if(q==null)q=f
p=q!=null&&r!=null&&r!==9999?r/q:f
c=d.ok
c.toString
o=A.hL(A.dh(s.window,c).getPropertyValue("word-spacing"))
if(o==null)o=f
c=d.ok
c.toString
n=A.hL(A.dh(s.window,c).getPropertyValue("letter-spacing"))
if(n==null)n=f
c=d.ok
c.toString
m=A.hL(A.dh(s.window,c).getPropertyValue("margin-bottom"))
if(m==null)m=f
l=d.jl(e)
k=d.jf(p===this.b?f:p)
j=d.je(n===9999?f:n)
i=d.jm(o===9999?f:o)
h=d.jg(m===9999?f:m)
g=k||j||i||h
if(!l&&!g)return
A.bA(f,f)
if(l)A.bA(f,f)
if(g)d.df()},
$S:31}
A.jf.prototype={
$1(a){},
$S:11}
A.jd.prototype={
$1(a){var s,r,q,p,o=this.a
if(!o.il(a))return
s=o.hW(a)
if(s!=null){r=s.a
q=v.G.document.activeElement
if(q!=null)r=q===r||r.contains(q)
else r=!1
r=!r}else r=!1
if(r){p=o.hV(s.a)
if(p!=null)p.focus($.rc())}},
$S:0}
A.dO.prototype={
bo(a,b,c,d,e){var s=this,r=d==null?s.e:d,q=J.B(b,B.h)?s.x:A.hE(b),p=J.B(a,B.h)?s.y:A.hE(a),o=J.B(e,B.h)?s.z:A.hE(e),n=J.B(c,B.h)?s.Q:A.hE(c)
return new A.dO(s.a,!1,s.c,s.d,r,s.f,s.r,s.w,q,p,o,n)},
js(a){return this.bo(B.h,B.h,a,null,B.h)},
ju(a){return this.bo(B.h,B.h,B.h,null,a)},
jq(a){return this.bo(a,B.h,B.h,null,B.h)},
jr(a){return this.bo(B.h,a,B.h,null,B.h)},
jt(a){return this.bo(B.h,B.h,B.h,a,B.h)},
bX(a,b,c,d){var s=this,r=a==null?s.a:a,q=d==null?s.c:d,p=c==null?s.d:c,o=b==null?s.f:b
return new A.dO(r,!1,q,p,s.e,o,s.r,s.w,s.x,s.y,s.z,s.Q)},
d1(a){return this.bX(a,null,null,null)},
jH(a){return this.bX(null,null,a,null)},
jI(a){return this.bX(null,null,null,a)},
eY(a){return this.bX(null,a,null,null)}}
A.mx.prototype={}
A.i8.prototype={
b6(a){var s,r,q
if(a!==this.a){this.a=a
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.D)(s),++q)s[q].$1(a)}}}
A.h8.prototype={
jM(){var s,r,q=this,p=v.G
p.window.removeEventListener("focus",q.ge1())
p.window.removeEventListener("blur",q.gdK())
p.document.removeEventListener("visibilitychange",q.geJ())
for(p=q.d,s=p.length,r=0;r<p.length;p.length===s||(0,A.D)(p),++r)p[r].a6()
B.b.q(p)},
ge1(){var s,r=this,q=r.e
if(q===$){s=A.at(new A.nT(r))
r.e!==$&&A.a3()
r.e=s
q=s}return q},
gdK(){var s,r=this,q=r.f
if(q===$){s=A.at(new A.nS(r))
r.f!==$&&A.a3()
r.f=s
q=s}return q},
geJ(){var s,r=this,q=r.r
if(q===$){s=A.at(new A.nU(r))
r.r!==$&&A.a3()
r.r=s
q=s}return q},
iF(a){if(this.c.b.a===0)this.b6(B.an)
else this.b6(B.x)}}
A.nT.prototype={
$1(a){this.a.b6(B.x)},
$S:0}
A.nS.prototype={
$1(a){this.a.b6(B.ao)},
$S:0}
A.nU.prototype={
$1(a){var s=v.G
if(J.B(s.document.visibilityState,"visible"))this.a.b6(B.x)
else if(J.B(s.document.visibilityState,"hidden"))this.a.b6(B.ap)},
$S:0}
A.fw.prototype={
hK(a){return v.G.window.matchMedia(a)},
cX(a,b){var s=A.a0(new A.mp(b)),r=this.a.aI(a,new A.mq(this,a))
r.a.addEventListener("change",s)
r.b.push(s)
b.$1(r.gkq())},
hj(a){var s,r=this.a.t(0,a)
if(r!=null){s=r.b
B.b.H(s,r.ghg())
B.b.q(s)}}}
A.mp.prototype={
$1(a){var s=a.matches
if(s==null)s=!1
this.a.$1(s)},
$S:2}
A.mq.prototype={
$0(){return new A.co(this.a.hK(this.b),A.e([],t.bA))},
$S:46}
A.co.prototype={
gkq(){var s=this.a,r=A.aq(s,"MediaQueryList")
if(!r)return!1
return s.matches},
hh(a){this.a.removeEventListener("change",a)}}
A.h0.prototype={
jy(a,b){var s=this.a.b.h(0,a),r=s==null?null:s.ga_().a
switch(b.a){case 1:if(a!==this.eI(v.G.document.activeElement))if(r!=null)r.focus($.rc())
break
case 0:if(r!=null)r.blur()
break}},
gi8(){var s,r=this,q=r.f
if(q===$){s=A.at(new A.nE(r))
r.f!==$&&A.a3()
r.f=s
q=s}return q},
gi9(){var s,r=this,q=r.r
if(q===$){s=A.at(new A.nF(r))
r.r!==$&&A.a3()
r.r=s
q=s}return q},
ge9(){var s,r=this,q=r.w
if(q===$){s=A.at(new A.nG(r))
r.w!==$&&A.a3()
r.w=s
q=s}return q},
gea(){var s,r=this,q=r.x
if(q===$){s=A.at(new A.nH(r))
r.x!==$&&A.a3()
r.x=s
q=s}return q},
e7(a){var s,r=this,q=r.eI(a),p=r.c
if(q==p)return
if(q==null){p.toString
s=new A.cS(p,B.cA,B.cy)}else s=new A.cS(q,B.am,r.d)
r.cU(p,!0)
r.cU(q,!1)
r.c=q
r.b.$1(s)},
eI(a){var s=$.ak().ga1().k8(a)
return s==null?null:s.a},
ie(a){var s=this,r=s.a.b.h(0,a),q=r==null?null:r.ga_().a
r=q==null
if(!r)q.addEventListener("focusin",s.gi8())
if(!r)q.addEventListener("focusout",s.gi9())
s.cU(a,!0)},
cU(a,b){var s,r
if(a==null)return
s=this.a.b.h(0,a)
r=s==null?null:s.ga_().a
if(r!=null){s=A.a7(b?0:-1)
s.toString
r.setAttribute("tabindex",s)}}}
A.nE.prototype={
$1(a){this.a.e7(a.target)},
$S:0}
A.nF.prototype={
$1(a){var s=v.G
if(s.document.hasFocus()&&!J.B(s.document.activeElement,s.document.body))return
this.a.e7(a.relatedTarget)},
$S:0}
A.nG.prototype={
$1(a){var s=!1
if(A.aq(a,"KeyboardEvent")){s=a.shiftKey
if(s==null)s=!1}if(s)this.a.d=B.cz},
$S:0}
A.nH.prototype={
$1(a){this.a.d=B.al},
$S:0}
A.fL.prototype={
jX(a){this.e.t(0,a)
this.d.t(0,a)
this.f.t(0,a)},
R(){var s,r,q=this,p=q.e,o=A.i(p).i("ah<1>")
o=A.P(new A.ah(p,o),o.i("d.E"))
B.b.H(o,q.gjW())
q.c=new A.f7(A.y(t.f1,t.B),A.e([],t.p))
q.d.q(0)
p.q(0)
q.f.q(0)
B.b.q(q.w)
B.b.q(q.r)
p=t.gO
p=A.P(new A.aY(q.x.a,p),p.i("d.E"))
o=p.length
s=0
for(;s<p.length;p.length===o||(0,A.D)(p),++s){r=p[s]
r.gjU().R()
r.gjU().gda().remove()}q.x=new A.eZ(A.e([],t.l))
q.y=null}}
A.f7.prototype={}
A.n6.prototype={
kV(){if(this.a==null){var s=A.at(new A.n7())
this.a=s
v.G.document.addEventListener("touchstart",s)}}}
A.n7.prototype={
$1(a){},
$S:0}
A.mX.prototype={
hI(){if("PointerEvent" in v.G.window){var s=new A.op(A.y(t.S,t.hd),this,A.e([],t.cR))
s.fX()
return s}throw A.b(A.V("This browser does not support pointer events which are necessary to handle interactions with Flutter Web apps."))}}
A.eW.prototype={
kx(a,b){var s,r,q,p,o=this,n=null,m="pointerup"
if(!$.ak().c.c){b.slice(0)
A.eJ(n,n,new A.cO())
return}if(o.c){s=o.a.a
r=s[0]
q=a.timeStamp
q.toString
r.push(new A.el(b,a,A.e2(q)))
if(J.B(a.type,m))if(!J.B(a.target,s[2]))o.e0()}else if(J.B(a.type,"pointerdown")){p=a.target
if(p!=null&&A.aq(p,"Element")&&p.hasAttribute("flt-tappable")){o.c=!0
s=a.target
s.toString
r=A.aX(B.A,o.ghL())
q=a.timeStamp
q.toString
o.a=new A.en([A.e([new A.el(b,a,A.e2(q))],t.cE),!1,s,r])}else{b.slice(0)
A.eJ(n,n,new A.cO())}}else{if(J.B(a.type,m)){s=a.timeStamp
s.toString
A.e2(s)}b.slice(0)
A.eJ(n,n,new A.cO())}},
hM(){var s,r,q=this
if(!q.c)return
s=q.a.a
r=s[2]
q.a=new A.en([s[0],!0,r,A.aX(B.aK,q.giC())])},
iD(){if(!this.c)return
this.e0()},
e0(){var s,r,q,p,o=this.a.a
o[3].a6()
s=A.e([],t.I)
for(o=o[0],r=o.length,q=0;q<o.length;o.length===r||(0,A.D)(o),++q){p=o[q]
J.B(p.b.type,"pointerup")
B.b.P(s,p.a)}s.slice(0)
$.ak()
A.eJ(null,null,new A.cO())
this.a=null
this.c=!1}}
A.mZ.prototype={
l(a){return"pointers:"+("PointerEvent" in v.G.window)}}
A.fv.prototype={}
A.nQ.prototype={
ghv(){return $.uN().gkw()},
R(){var s,r,q,p
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.D)(s),++q){p=s[q]
p.b.removeEventListener(p.a,p.c)}B.b.q(s)},
jo(a,b,c){this.b.push(A.t1(b,new A.nR(c),null,a))},
aV(a,b){return this.ghv().$2(a,b)}}
A.nR.prototype={
$1(a){var s=$.a5
if((s==null?$.a5=A.b3():s).di(a))this.a.$1(a)},
$S:0}
A.oV.prototype={
gij(){return this.a.b.c instanceof A.fi},
eb(a,b){if(b==null)return!1
return Math.abs(b- -3*a)>1},
im(a){var s,r,q,p,o,n,m=this
if($.S().ga5()===B.u)return!1
if(m.eb(a.deltaX,a.wheelDeltaX)||m.eb(a.deltaY,a.wheelDeltaY))return!1
if(!(B.c.ah(a.deltaX,120)===0&&B.c.ah(a.deltaY,120)===0)){s=a.wheelDeltaX
if(B.c.ah(s==null?1:s,120)===0){s=a.wheelDeltaY
s=B.c.ah(s==null?1:s,120)===0}else s=!1}else s=!0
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
hH(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=null
if(c.im(a)){s=B.M
r=-2}else{s=B.L
r=-1}q=a.deltaX
p=a.deltaY
switch(J.a9(a.deltaMode)){case 1:o=$.tV
if(o==null){o=v.G
n=A.an(o.document,"div")
m=n.style
A.z(m,"font-size","initial")
A.z(m,"display","none")
o.document.body.append(n)
o=A.dh(o.window,n).getPropertyValue("font-size")
if(B.a.E(o,"px"))l=A.n_(A.au(o,"px",""))
else l=b
n.remove()
o=$.tV=l==null?16:l/4}q*=o
p*=o
break
case 2:o=c.a.b
q*=o.gfo().a
p*=o.gfo().b
break
case 0:if($.S().ga0()===B.r){o=$.aS()
m=o.gZ()
q*=m
o=o.gZ()
p*=o}break
default:break}k=A.e([],t.I)
o=c.a
m=o.b
j=A.un(a,m,b)
if($.S().ga0()===B.r){i=o.e
h=i==null
if(h)g=b
else{g=$.rn()
g=i.f.I(g)}if(g!==!0){if(h)i=b
else{h=$.ro()
h=i.f.I(h)
i=h}f=i===!0}else f=!0}else f=!1
i=a.ctrlKey&&!f
o=o.d
m=m.a
h=j.a
if(i){i=a.timeStamp
i.toString
i=A.e2(i)
g=$.aS()
e=g.gZ()
g=g.gZ()
d=a.buttons
d.toString
o.jC(k,J.a9(d),B.t,r,s,h*e,j.b*g,1,1,Math.exp(-p/200),B.bY,i,m)}else{i=a.timeStamp
i.toString
i=A.e2(i)
g=$.aS()
e=g.gZ()
g=g.gZ()
d=a.buttons
d.toString
o.jE(k,J.a9(d),B.t,r,s,new A.oW(c),h*e,j.b*g,1,1,q,p,B.bX,i,m)}c.c=a
c.d=s===B.M
return k},
ig(a){var s=this,r=$.a5
if(!(r==null?$.a5=A.b3():r).di(a))return
s.f=s.e=!1
s.aV(a,s.hH(a))
if(A.z5()&&s.gij()){if(!(s.e&&!s.f))a.preventDefault()}else if(!s.e)a.preventDefault()}}
A.oW.prototype={
$1$allowPlatformDefault(a){var s=this.a
if(a)s.e=!0
else s.f=!0},
$0(){return this.$1$allowPlatformDefault(!1)},
$S:49}
A.b9.prototype={
l(a){return A.pP(this).l(0)+"(change: "+this.a.l(0)+", buttons: "+this.b+")"}}
A.cV.prototype={
fT(a,b){var s
if(this.a!==0)return this.dt(b)
s=(b===0&&a>-1?A.yJ(a):b)&1073741823
this.a=s
return new A.b9(B.bV,s)},
dt(a){var s=a&1073741823,r=this.a
if(r===0&&s!==0)return new A.b9(B.t,r)
this.a=s
return new A.b9(s===0?B.t:B.E,s)},
ds(a){if(this.a!==0&&(a&1073741823)===0){this.a=0
return new A.b9(B.af,0)}return null},
fU(a){if((a&1073741823)===0){this.a=0
return new A.b9(B.t,0)}return null},
fV(a){var s
if(this.a===0)return null
s=this.a=(a==null?0:a)&1073741823
if(s===0)return new A.b9(B.af,s)
else return new A.b9(B.E,s)}}
A.op.prototype={
cC(a){return this.r.aI(a,new A.or())},
ep(a){if(J.B(a.pointerType,"touch"))this.r.t(0,a.pointerId)},
co(a,b,c,d){this.jo(a,b,new A.oq(this,d,c))},
cn(a,b,c){return this.co(a,b,c,!0)},
fX(){var s=this,r=s.a.b,q=r.ga_().a
s.cn(q,"pointerdown",new A.ot(s))
r=r.c
s.cn(r.gck(),"pointermove",new A.ou(s))
s.co(q,"pointerleave",new A.ov(s),!1)
s.cn(r.gck(),"pointerup",new A.ow(s))
s.co(q,"pointercancel",new A.ox(s),!1)
s.b.push(A.t1("wheel",new A.oy(s),!1,q))},
cz(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i=c.pointerType
i.toString
s=this.ei(i)
i=c.tiltX
i.toString
i=J.rs(i)
r=c.tiltY
r.toString
i=i>J.rs(r)?c.tiltX:c.tiltY
i.toString
r=c.timeStamp
r.toString
q=A.e2(r)
p=c.pressure
r=this.a
o=r.b
n=A.un(c,o,d)
m=e==null?this.aY(c):e
l=$.aS()
k=l.gZ()
l=l.gZ()
j=p==null?0:p
r.d.jD(a,b.b,b.a,m,s,n.a*k,n.b*l,j,1,B.N,i/180*3.141592653589793,q,o.a)},
be(a,b,c){return this.cz(a,b,c,null,null)},
hR(a){var s,r
if("getCoalescedEvents" in a){s=a.getCoalescedEvents()
s=B.b.eV(s,t.m)
r=new A.c_(s.a,s.$ti.i("c_<1,h>"))
if(!r.gC(r))return r}return A.e([a],t.O)},
ei(a){var s
A:{if("mouse"===a){s=B.L
break A}if("pen"===a){s=B.ag
break A}if("touch"===a){s=B.K
break A}s=B.ah
break A}return s},
aY(a){var s,r=a.pointerType
r.toString
s=this.ei(r)
A:{if(B.L===s){r=-1
break A}if(B.ag===s||B.bW===s){r=-4
break A}r=B.M===s?A.av(A.ag("Unreachable")):null
if(B.K===s||B.ah===s){r=a.pointerId
r.toString
r=J.a9(r)
break A}}return r}}
A.or.prototype={
$0(){return new A.cV()},
$S:50}
A.oq.prototype={
$1(a){var s,r,q,p,o,n,m,l,k
if(this.b){s=this.a.a.e
if(s!=null){r=a.getModifierState("Alt")
q=a.getModifierState("Control")
p=a.getModifierState("Meta")
o=a.getModifierState("Shift")
n=a.timeStamp
n.toString
m=$.vd()
l=$.ve()
k=$.rg()
s.bQ(m,l,k,r?B.n:B.l,n)
m=$.rn()
l=$.ro()
k=$.rh()
s.bQ(m,l,k,q?B.n:B.l,n)
r=$.rk()
m=$.rl()
l=$.ri()
s.bQ(r,m,l,p?B.n:B.l,n)
r=$.vf()
q=$.vg()
m=$.rj()
s.bQ(r,q,m,o?B.n:B.l,n)}}this.c.$1(a)},
$S:0}
A.ot.prototype={
$1(a){var s,r,q=this.a,p=q.aY(a),o=A.e([],t.I),n=q.cC(p),m=a.buttons
m.toString
s=n.ds(J.a9(m))
if(s!=null)q.be(o,s,a)
m=J.a9(a.button)
r=a.buttons
r.toString
q.be(o,n.fT(m,J.a9(r)),a)
q.aV(a,o)
if(J.B(a.target,q.a.b.ga_().a)){a.preventDefault()
A.aX(B.A,new A.os(q))}},
$S:2}
A.os.prototype={
$0(){$.ak().gcW().jy(this.a.a.b.a,B.am)},
$S:1}
A.ou.prototype={
$1(a){var s,r,q,p,o=this.a,n=o.aY(a),m=o.cC(n),l=A.e([],t.I)
for(s=J.T(o.hR(a));s.m();){r=s.gn()
q=r.buttons
q.toString
p=m.ds(J.a9(q))
if(p!=null)o.cz(l,p,r,a.target,n)
q=r.buttons
q.toString
o.cz(l,m.dt(J.a9(q)),r,a.target,n)}o.aV(a,l)},
$S:2}
A.ov.prototype={
$1(a){var s,r=this.a,q=r.cC(r.aY(a)),p=A.e([],t.I),o=a.buttons
o.toString
s=q.fU(J.a9(o))
if(s!=null){r.be(p,s,a)
r.aV(a,p)}},
$S:2}
A.ow.prototype={
$1(a){var s,r,q,p=this.a,o=p.aY(a),n=p.r
if(n.I(o)){s=A.e([],t.I)
n=n.h(0,o)
n.toString
r=a.buttons
q=n.fV(r==null?null:J.a9(r))
p.ep(a)
if(q!=null){p.be(s,q,a)
p.aV(a,s)}}},
$S:2}
A.ox.prototype={
$1(a){var s,r=this.a,q=r.aY(a),p=r.r
if(p.I(q)){s=A.e([],t.I)
p.h(0,q).a=0
r.ep(a)
r.be(s,new A.b9(B.ae,0),a)
r.aV(a,s)}},
$S:2}
A.oy.prototype={
$1(a){this.a.ig(a)},
$S:0}
A.cY.prototype={}
A.oc.prototype={
c_(a,b,c){return this.a.aI(a,new A.od(b,c))}}
A.od.prototype={
$0(){return new A.cY(this.a,this.b)},
$S:51}
A.mY.prototype={
e3(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1){var s,r=$.bd().a.h(0,c),q=r.b,p=r.c
r.b=j
r.c=k
s=r.a
if(s==null)s=0
return A.t5(a,b,c,d,e,f,!1,h,i,j-q,k-p,j,k,l,s,m,n,o,a0,a1,a2,a3,a4,a5,a6,a7,a8,!1,a9,b0,b1)},
aX(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6){return this.e3(a,b,c,d,e,f,g,null,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6)},
cG(a,b,c){var s=$.bd().a.h(0,a)
return s.b!==b||s.c!==c},
aB(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9){var s,r=$.bd().a.h(0,c),q=r.b,p=r.c
r.b=i
r.c=j
s=r.a
if(s==null)s=0
return A.t5(a,b,c,d,e,f,!1,null,h,i-q,j-p,i,j,k,s,l,m,n,o,a0,a1,a2,a3,a4,a5,B.N,a6,!0,a7,a8,a9)},
d0(a,b,c,d,e,f,g,h,i,j,k,l,m,a0,a1,a2,a3){var s,r,q,p,o,n=this
if(a0===B.N)switch(c.a){case 1:$.bd().c_(d,g,h)
a.push(n.aX(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
break
case 3:s=$.bd()
r=s.a.I(d)
s.c_(d,g,h)
if(!r)a.push(n.aB(b,B.J,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.aX(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
s.b=b
break
case 4:s=$.bd()
r=s.a.I(d)
s.c_(d,g,h).a=$.tF=$.tF+1
if(!r)a.push(n.aB(b,B.J,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
if(n.cG(d,g,h))a.push(n.aB(0,B.t,d,0,0,e,!1,0,g,h,0,0,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.aX(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
s.b=b
break
case 5:a.push(n.aX(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
$.bd().b=b
break
case 6:case 0:s=$.bd()
q=s.a
p=q.h(0,d)
p.toString
if(c===B.ae){g=p.b
h=p.c}if(n.cG(d,g,h))a.push(n.aB(s.b,B.E,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.aX(b,c,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
if(e===B.K){a.push(n.aB(0,B.bU,d,0,0,e,!1,0,g,h,0,0,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
q.t(0,d)}break
case 2:s=$.bd().a
o=s.h(0,d)
a.push(n.aX(b,c,d,0,0,e,!1,0,o.b,o.c,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
s.t(0,d)
break
case 7:case 8:case 9:break}else switch(a0.a){case 1:case 2:case 3:s=$.bd()
r=s.a.I(d)
s.c_(d,g,h)
if(!r)a.push(n.aB(b,B.J,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
if(n.cG(d,g,h))if(b!==0)a.push(n.aB(b,B.E,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
else a.push(n.aB(b,B.t,d,0,0,e,!1,0,g,h,0,i,j,0,0,0,0,0,k,l,m,0,a1,a2,a3))
a.push(n.e3(b,c,d,0,0,e,!1,f,0,g,h,0,i,j,0,0,0,0,0,k,l,m,a0,0,a1,a2,a3))
break
case 0:break
case 4:break}},
jC(a,b,c,d,e,f,g,h,i,j,k,l,m){return this.d0(a,b,c,d,e,null,f,g,h,i,j,0,0,k,0,l,m)},
jE(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o){return this.d0(a,b,c,d,e,f,g,h,i,j,1,k,l,m,0,n,o)},
jD(a,b,c,d,e,f,g,h,i,j,k,l,m){return this.d0(a,b,c,d,e,null,f,g,h,i,1,0,0,j,k,l,m)}}
A.qB.prototype={}
A.n1.prototype={
he(a){$.bU.push(new A.n2(this))},
R(){var s,r
for(s=this.a,r=new A.dy(s,s.r,s.e);r.m();)s.h(0,r.d).a6()
s.q(0)
$.fP=null},
f6(a){var s,r,q,p,o,n=this,m=A.aq(a,"KeyboardEvent")
if(!m)return
s=new A.b4(a)
m=a.code
m.toString
if(a.type==="keydown"&&a.key==="Tab"&&a.isComposing)return
r=a.key
r.toString
if(!(r==="Meta"||r==="Shift"||r==="Alt"||r==="Control")&&n.c){r=n.a
q=r.h(0,m)
if(q!=null)q.a6()
if(a.type==="keydown")q=a.ctrlKey||s.gbB()||a.altKey||a.metaKey
else q=!1
if(q)r.j(0,m,A.aX(B.a1,new A.n3(n,m,s)))
else r.t(0,m)}p=a.getModifierState("Shift")?1:0
if(a.getModifierState("Alt")||a.getModifierState("AltGraph"))p|=2
if(a.getModifierState("Control"))p|=4
if(a.getModifierState("Meta"))p|=8
n.b=p
if(a.type==="keydown")if(a.key==="CapsLock")n.b=p|32
else if(a.code==="NumLock")n.b=p|16
else if(a.key==="ScrollLock")n.b=p|64
else if(a.key==="Meta"&&$.S().ga0()===B.D)n.b|=8
else if(a.code==="MetaLeft"&&a.key==="Process")n.b|=8
o=A.ab(["type",a.type,"keymap","web","code",a.code,"key",a.key,"location",J.a9(a.location),"metaState",n.b,"keyCode",J.a9(a.keyCode)],t.N,t.z)
$.ak().c2("flutter/keyevent",B.v.d5(o),new A.n4(s))}}
A.n2.prototype={
$0(){this.a.R()},
$S:1}
A.n3.prototype={
$0(){var s,r,q=this.a
q.a.t(0,this.b)
s=this.c.a
r=A.ab(["type","keyup","keymap","web","code",s.code,"key",s.key,"location",J.a9(s.location),"metaState",q.b,"keyCode",J.a9(s.keyCode)],t.N,t.z)
$.ak().c2("flutter/keyevent",B.v.d5(r),A.xT())},
$S:1}
A.n4.prototype={
$1(a){var s
if(a==null)return
if(A.oZ(t.P.a(B.v.f0(a)).h(0,"handled"))){s=this.a.a
s.preventDefault()
s.stopPropagation()}},
$S:11}
A.dR.prototype={
b5(){this.j2()},
j2(){var s,r,q,p,o,n=this,m=$.ak(),l=m.ga1()
for(s=l.b,s=new A.cG(s,s.r,s.e),r=n.d;s.m();){q=s.d.a
p=m.ga1().b.h(0,q)
q=p.a
o=n.a
o===$&&A.a8()
r.j(0,q,o.d3(p))}m=l.d
new A.Y(m,A.i(m).i("Y<1>")).ak(n.giG())
m=l.e
new A.Y(m,A.i(m).i("Y<1>")).ak(n.giI())},
iH(a){var s=$.ak().ga1().b.h(0,a),r=s.a,q=this.a
q===$&&A.a8()
this.d.j(0,r,q.d3(s))},
iJ(a){var s,r,q,p,o,n,m=this.d
if(!m.I(a))return
s=m.t(0,a)
r=s.e
if(r===$){m=A.e([],t.p)
q=t.S
p=t.t
o=A.e([],p)
p=A.e([],p)
n=A.e([],t.l)
s.e!==$&&A.a3()
r=s.e=new A.fL(new A.f7(A.y(t.f1,t.B),m),A.y(q,t.gT),A.y(q,t.bG),A.dz(q),o,p,new A.eZ(n))}r.R()}}
A.eP.prototype={
X(){return"Assertiveness."+this.b}}
A.hT.prototype={}
A.di.prototype={
l(a){var s=A.e([],t.s),r=this.a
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
return"AccessibilityFeatures"+A.a(s)},
S(a,b){if(b==null)return!1
if(J.ry(b)!==A.pP(this))return!1
return b instanceof A.di&&b.a===this.a},
gD(a){return B.d.gD(this.a)},
d2(a,b,c,d){var s=this.a
if(a!=null)s|=1
if(b!=null)s=b?s|4:s&4294967291
if(d!=null)s=d?s|16:s&4294967279
if(c!=null)s=c?s|32:s&4294967263
return new A.di(s)},
jG(a){return this.d2(null,null,a,null)},
jJ(a,b){return this.d2(null,a,null,b)},
jF(a){return this.d2(a,null,null,null)}}
A.dr.prototype={
X(){return"GestureMode."+this.b}}
A.jh.prototype={
sdw(a){var s,r,q
if(this.b)return
s=$.ak()
r=s.c
s.c=r.d1(r.a.jF(!0))
A.bA(null,null)
this.b=!0
s=$.ak()
r=this.b
q=s.c
if(r!==q.c)s.c=q.jI(r)},
i1(){var s=this,r=s.r
if(r==null){r=s.r=new A.eN(s.c)
r.d=new A.jl(s)}return r},
di(a){var s,r,q,p,o,n,m=this
if(B.b.E(B.bu,a.type)){s=m.i1()
s.toString
r=m.c.$0()
q=r.b
p=B.d.ah(q,1000)
o=B.d.aC(q-p,1000)
n=r.a
r=r.c
s.sjL(new A.aD(A.f1(n+o+500,p,r),p,r))
if(m.f!==B.a2){m.f=B.a2
m.ef()}}return m.d.a.fZ(a)},
ef(){var s,r
for(s=this.w,r=0;!1;++r)s[r].$1(this.f)}}
A.jm.prototype={
$0(){return new A.aD(Date.now(),0,!1)},
$S:52}
A.jl.prototype={
$0(){var s=this.a
if(s.f===B.G)return
s.f=B.G
s.ef()},
$S:1}
A.ji.prototype={
hb(a,b){$.bU.push(new A.jk(this))},
hT(){var s,r,q,p,o,n,m=this,l=t.fF,k=A.dz(l)
for(r=m.w,q=r.length,p=0;p<r.length;r.length===q||(0,A.D)(r),++p)r[p].l_(new A.jj(m,k))
for(r=A.tz(k,k.r,k.$ti.c),q=m.e,o=r.$ti.c;r.m();){n=r.d
if(n==null)n=o.a(n)
q.t(0,n.gkf())
n.R()}m.w=A.e([],t.q)
m.r=A.y(t.S,l)
try{l=m.x
r=l.length
if(r!==0){for(p=0;p<l.length;l.length===r||(0,A.D)(l),++p){s=l[p]
s.$0()}m.x=A.e([],t.c)}}finally{}},
kM(){var s,r=this,q=r.e,p=A.i(q).i("ah<1>"),o=A.P(new A.ah(q,p),p.i("d.E")),n=o.length
for(s=0;s<n;++s)q.h(0,o[s])
r.hT()
r.c=null
q.q(0)
r.r.q(0)
B.b.q(r.w)
B.b.q(r.x)}}
A.jk.prototype={
$0(){},
$S:1}
A.jj.prototype={
$1(a){this.a.r.h(0,a.gkf())
this.b.A(0,a)
return!0},
$S:53}
A.na.prototype={}
A.n9.prototype={
fZ(a){var s=A.aq(a,"KeyboardEvent")
if(s)if(J.B(a.key,"Tab"))return!0
if(!this.gfd())return!0
else return this.cf(a)},
geM(){var s,r=this,q=r.a
if(q===$){s=r.ej()
r.a!==$&&A.a3()
r.a=s
q=s}return q}}
A.j2.prototype={
gfd(){return this.b!=null},
cf(a){var s,r=this
if(r.b==null)return!0
s=$.a5
if((s==null?$.a5=A.b3():s).b)return!0
if(!B.cj.E(0,a.type))return!0
if(!J.B(a.target,r.b))return!0
s=$.a5;(s==null?$.a5=A.b3():s).sdw(!0)
s=r.b
if(s!=null)s.remove()
r.b=null
return!1},
ej(){var s,r,q=this.b=A.an(v.G.document,"flt-semantics-placeholder")
q.addEventListener("click",A.at(new A.j3(this)),!0)
s=A.a7("button")
s.toString
q.setAttribute("role",s)
s=A.a7("polite")
s.toString
q.setAttribute("aria-live",s)
s=A.a7("0")
s.toString
q.setAttribute("tabindex",s)
s=this.b
if(s!=null){r=A.a7("Enable accessibility")
r.toString
s.setAttribute("aria-label",r)}s=q.style
A.z(s,"position","absolute")
A.z(s,"left","-1px")
A.z(s,"top","-1px")
A.z(s,"width","1px")
A.z(s,"height","1px")
return q}}
A.j3.prototype={
$1(a){this.a.cf(a)},
$S:0}
A.ms.prototype={
gfd(){return this.c!=null},
cf(a){var s,r,q,p,o,n,m,l,k,j,i=this
if(i.c==null)return!0
if(i.e){if($.S().ga5()!==B.q||J.B(a.type,"touchend")||J.B(a.type,"pointerup")||J.B(a.type,"click"))i.R()
return!0}s=$.a5
if((s==null?$.a5=A.b3():s).b)return!0
if(++i.d>=20)return i.e=!0
if(!B.ck.E(0,a.type))return!0
if(i.b!=null)return!1
r=A.e4("activationPoint")
switch(a.type){case"click":r.sd6(new A.dg(a.offsetX,a.offsetY))
break
case"touchstart":case"touchend":s=new A.e9(a.changedTouches,t.dO).gY(0)
r.sd6(new A.dg(s.clientX,s.clientY))
break
case"pointerdown":case"pointerup":r.sd6(new A.dg(a.clientX,a.clientY))
break
default:return!0}q=i.c.getBoundingClientRect()
s=q.left
p=q.right
o=q.left
n=q.top
m=q.bottom
l=q.top
k=r.aN().a-(s+(p-o)/2)
j=r.aN().b-(n+(m-l)/2)
if(k*k+j*j<1){i.e=!0
i.b=A.aX(B.aL,new A.mu(i))
return!1}return!0},
ej(){var s,r,q=this.c=A.an(v.G.document,"flt-semantics-placeholder")
q.addEventListener("click",A.at(new A.mt(this)),!0)
s=A.a7("button")
s.toString
q.setAttribute("role",s)
s=this.c
if(s!=null){r=A.a7("Enable accessibility")
r.toString
s.setAttribute("aria-label",r)}s=q.style
A.z(s,"position","absolute")
A.z(s,"left","0")
A.z(s,"top","0")
A.z(s,"right","0")
A.z(s,"bottom","0")
return q},
R(){var s=this.c
if(s!=null)s.remove()
this.b=this.c=null}}
A.mu.prototype={
$0(){this.a.R()
var s=$.a5;(s==null?$.a5=A.b3():s).sdw(!0)},
$S:1}
A.mt.prototype={
$1(a){this.a.cf(a)},
$S:0}
A.nb.prototype={}
A.mr.prototype={
l(a){return A.pP(this).l(0)+"("+this.a+", "+A.a(this.b)+")"}}
A.mW.prototype={
l(a){return"PlatformException("+this.a+", "+A.a(this.b)+", "+A.a(this.c)+")"}}
A.lT.prototype={
d5(a){return J.ru(B.m.gaO(B.F.b3(B.e.jY(a))))},
f0(a){return B.e.aP(B.P.b3(J.qa(B.aa.gaO(a))))}}
A.lU.prototype={
k_(a){return B.v.d5(A.ab(["method",a.a,"args",a.b],t.N,t.z))},
jN(a){var s,r,q=null,p=B.v.f0(a)
if(!t.j.b(p))throw A.b(A.aa("Expected envelope List, got "+A.a(p),q,q))
s=J.ap(p)
if(s.gk(p)===1)return s.h(p,0)
r=!1
if(s.gk(p)===3)if(typeof s.h(p,0)=="string")r=s.h(p,1)==null||typeof s.h(p,1)=="string"
if(r)throw A.b(new A.mW(A.aP(s.h(p,0)),A.bT(s.h(p,1)),s.h(p,2)))
throw A.b(A.aa("Invalid envelope: "+A.a(p),q,q))}}
A.iy.prototype={}
A.fj.prototype={}
A.n5.prototype={}
A.iI.prototype={}
A.lP.prototype={}
A.hU.prototype={}
A.jn.prototype={}
A.np.prototype={
ku(a){$.ak().c2("flutter/textinput",B.U.k_(new A.mr("TextInputClient.onFocusReceived",[a])),new A.nq())}}
A.nq.prototype={
$1(a){if(a==null)return
if(!A.oZ(B.U.jN(a)))$.b0().$1("Text input client did not acquire focus after platform focus received.")},
$S:11}
A.fl.prototype={
hc(){var s,r,q,p,o,n,m,l,k,j
if($.S().ga0()===B.o){for(s=$.ak().ga1(),r=s.b,q=new A.cG(r,r.r,r.e),p=A.tY,o=this.ge8(),n=t.H,m=t.m;q.m();){l=r.h(0,q.d.a).ga_()
k=$.A.eT(o,n,m)
if(typeof k=="function")A.av(A.ax("Attempting to rewrap a JS function.",null))
j=function(a,b){return function(c){return a(b,c,arguments.length)}}(p,k)
j[$.eL()]=k
l.e.addEventListener("focusin",j)}s=s.d
new A.Y(s,A.i(s).i("Y<1>")).ak(this.ghl())}},
gh1(){var s,r,q,p=this,o=null,n=p.f
if(n===$){s=$.a5
if((s==null?$.a5=A.b3():s).b){s=A.wG(p)
r=s}else{if($.S().ga0()===B.o)q=new A.lP(p,A.y(t.N,t.i),A.e([],t.V),$,$,$,o,o)
else if($.S().ga0()===B.H)q=new A.hU(p,A.y(t.N,t.i),A.e([],t.V),$,$,$,o,o)
else if($.S().ga5()===B.q)q=new A.n5(p,A.y(t.N,t.i),A.e([],t.V),$,$,$,o,o)
else q=$.S().ga5()===B.u?new A.jn(p,A.y(t.N,t.i),A.e([],t.V),$,$,$,o,o):A.w1(p)
r=q}p.f!==$&&A.a3()
n=p.f=r}return n},
hm(a){$.ak().ga1().b.h(0,a).ga_().e.addEventListener("focusin",A.at(this.ge8()))},
i7(a){var s,r=a.target
if(r==null)return
if(r.classList.contains("flt-text-editing")){s=this.a;(s===$?this.a=new A.np():s).ku(null)}}}
A.eQ.prototype={
S(a,b){if(b==null)return!1
return b instanceof A.eQ&&b.a===this.a&&b.b===this.b},
gD(a){return A.bI(this.a,this.b,B.i,B.i)},
l(a){return"BitmapSize("+this.a+", "+this.b+")"}}
A.iA.prototype={
h9(a,b){var s=this,r=b.ak(new A.iB(s))
s.d=r
r=A.up(new A.iC(s))
s.c=r
r.observe(s.b)},
B(){var s,r=this
r.dB()
s=r.c
s===$&&A.a8()
s.disconnect()
s=r.d
s===$&&A.a8()
if(s!=null)s.a6()
r.e.B()},
gfh(){var s=this.e
return new A.Y(s,A.i(s).i("Y<1>"))},
eX(){var s=$.aS().gZ(),r=this.b
return new A.bq(r.clientWidth*s,r.clientHeight*s)},
eW(a,b){return B.aD}}
A.iB.prototype={
$1(a){this.a.e.A(0,null)},
$S:54}
A.iC.prototype={
$2(a,b){var s,r,q,p
for(s=a.$ti,r=new A.b6(a,a.gk(0),s.i("b6<E.E>")),q=this.a.e,s=s.i("E.E");r.m();){p=r.d
if(p==null)s.a(p)
if(!q.gbh())A.av(q.bc())
q.b_(null)}},
$S:31}
A.f3.prototype={
B(){}}
A.fh.prototype={
iL(a){this.c.A(0,null)},
B(){this.dB()
var s=this.b
s===$&&A.a8()
s.b.removeEventListener(s.a,s.c)
this.c.B()},
gfh(){var s=this.c
return new A.Y(s,A.i(s).i("Y<1>"))},
eX(){var s,r,q,p=A.e4("windowInnerWidth"),o=A.e4("windowInnerHeight"),n=v.G,m=n.window.visualViewport,l=$.aS().gZ()
if(m!=null)if($.S().ga0()===B.o){s=n.document.documentElement.clientWidth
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
o.b=n*l}return new A.bq(p.aN(),o.aN())},
eW(a,b){var s=$.aS().gZ(),r=v.G,q=r.window.visualViewport,p=A.e4("windowInnerHeight")
if(q!=null)if($.S().ga0()===B.o&&!b)p.b=r.document.documentElement.clientHeight*s
else{r=q.height
r.toString
p.b=r*s}else{r=r.window.innerHeight
r.toString
p.b=r*s}p.aN()
return new A.h2()}}
A.f5.prototype={
eA(){var s,r=this,q=v.G.window,p=r.b
r.d=q.matchMedia("(resolution: "+A.a(p)+"dppx)")
q=r.d
q===$&&A.a8()
p=A.at(r.giw())
s=A.a7(A.ab(["once",!0,"passive",!0],t.N,t.K))
s.toString
q.addEventListener("change",p,s)},
ix(a){var s=this,r=s.a.gZ()
s.b=r
s.c.A(0,r)
s.eA()}}
A.j7.prototype={
dz(a){var s=this.r
if(a!==s){if(s!=null)s.remove()
this.r=a
this.d.append(a)}}}
A.iD.prototype={
gck(){var s=this.b
s===$&&A.a8()
return s},
eS(a){A.z(a.style,"width","100%")
A.z(a.style,"height","100%")
A.z(a.style,"display","block")
A.z(a.style,"overflow","hidden")
A.z(a.style,"position","relative")
A.z(a.style,"touch-action","none")
this.a.appendChild(a)
$.q9()
this.b!==$&&A.ra()
this.b=a},
gda(){return this.a}}
A.fi.prototype={
gck(){return v.G.window},
eS(a){var s=a.style
A.z(s,"position","absolute")
A.z(s,"top","0")
A.z(s,"right","0")
A.z(s,"bottom","0")
A.z(s,"left","0")
this.a.append(a)
$.q9()},
hq(){var s,r,q,p
for(s=v.G,r=s.document.head.querySelectorAll('meta[name="viewport"]'),q=new A.cj(r,t.cl);q.m();)A.aZ(r.item(q.b)).remove()
p=A.an(s.document,"meta")
r=A.a7("")
r.toString
p.setAttribute("flt-viewport",r)
p.name="viewport"
p.content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no"
s.document.head.append(p)
$.q9()},
gda(){return this.a}}
A.ff.prototype={
fq(a,b){var s=a.a
this.b.j(0,s,a)
if(b!=null)this.c.j(0,s,b)
this.d.A(0,s)
return a},
kL(a){return this.fq(a,null)},
f2(a){var s,r=this.b,q=r.h(0,a)
if(q==null)return null
r.t(0,a)
s=this.c.t(0,a)
this.e.A(0,a)
q.R()
return s},
k8(a){var s,r=a==null?null:a.closest("flutter-view[flt-view-id]")
if(r==null)return null
s=r.getAttribute("flt-view-id")
s.toString
return this.b.h(0,A.cf(s,null))}}
A.lL.prototype={}
A.pm.prototype={
$0(){return null},
$S:55}
A.nI.prototype={
al(a){return this.kp(a)},
kp(a0){var s=0,r=A.r(t.x),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a
var $async$al=A.t(function(a1,a2){if(a1===1)return A.o(a2,r)
for(;;)switch(s){case 0:b=A.e([],t.c8)
for(o=a0.a,n=o.length,m=0;m<o.length;o.length===n||(0,A.D)(o),++m){l=o[m]
for(k=l.b,j=k.length,i=0;i<k.length;k.length===j||(0,A.D)(k),++i)b.push(new A.nJ(p,k[i],l).$0())}h=A.e([],t.s)
g=A.y(t.N,t.d)
a=J
s=3
return A.k(A.ql(b,t.e7),$async$al)
case 3:o=a.T(a2)
case 4:if(!o.m()){s=5
break}n=o.gn()
f=n.a
e=null
d=n.b
e=d
c=f
if(e==null)h.push(c)
else g.j(0,c,e)
s=4
break
case 5:q=new A.da()
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$al,r)},
q(a){v.G.document.fonts.clear()},
bJ(a,b,c){return this.ip(a,b,c)},
ip(a,b,c){var s=0,r=A.r(t.gX),q,p=2,o=[],n=this,m,l,k,j,i
var $async$bJ=A.t(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:p=4
s=7
return A.k(n.bK(a,b,c),$async$bJ)
case 7:m=e
v.G.document.fonts.add(m)
p=2
s=6
break
case 4:p=3
i=o.pop()
j=A.N(i)
if(j instanceof A.ay){l=j
q=l
s=1
break}else{q=new A.dm()
s=1
break}s=6
break
case 3:s=2
break
case 6:q=null
s=1
break
case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$bJ,r)},
bK(a,b,c){return this.iq(a,b,c)},
iq(a,b,c){var s=0,r=A.r(t.m),q,p=2,o=[],n,m,l,k,j
var $async$bK=A.t(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:p=4
l=$.hF
n=A.yN(a,"url("+l.cj(b)+")",c)
s=7
return A.k(A.vL(n),$async$bK)
case 7:l=e
q=l
s=1
break
p=2
s=6
break
case 4:p=3
j=o.pop()
m=A.N(j)
$.b0().$1('Error while loading font family "'+a+'":\n'+A.a(m))
l=A.w0(b,m)
throw A.b(l)
s=6
break
case 3:s=2
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$bK,r)}}
A.nJ.prototype={
$0(){var s=0,r=A.r(t.e7),q,p=this,o,n,m,l
var $async$$0=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:o=p.b
n=o.a
m=A
l=n
s=3
return A.k(p.a.bJ(p.c.a,n,o.b),$async$$0)
case 3:q=new m.R(l,b)
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$$0,r)},
$S:56}
A.bC.prototype={
dE(a,b,c,d){var s,r,q,p=this,o=p.c,n=p.ga_().a
o.eS(n)
s=$.qo
s=s==null?null:s.gcA()
s=new A.mX(p,new A.mY(),s)
r=$.S().ga5()===B.q&&$.S().ga0()===B.o
if(r){r=$.uM()
s.a=r
r.kV()}s.f=s.hI()
p.z!==$&&A.ra()
p.z=s
s=p.ch.gfh().ak(p.gi4())
p.d!==$&&A.ra()
p.d=s
q=p.r
if(q===$){o=o.gda()
p.r!==$&&A.a3()
q=p.r=new A.lL(n,o)}$.eM()
o=A.a7(p.a)
o.toString
q.a.setAttribute("flt-view-id",o)
o=q.b
n=A.a7("canvaskit")
n.toString
o.setAttribute("flt-renderer",n)
n=A.a7("release")
n.toString
o.setAttribute("flt-build-mode",n)
n=A.a7("false")
n.toString
o.setAttribute("spellcheck",n)
$.bU.push(p.gbZ())},
R(){var s,r,q=this
if(q.f)return
q.f=!0
s=q.d
s===$&&A.a8()
s.a6()
q.ch.B()
s=q.z
s===$&&A.a8()
r=s.f
r===$&&A.a8()
r.R()
s=s.a
if(s!=null){r=s.a
if(r!=null){v.G.document.removeEventListener("touchstart",r)
s.a=null}}q.ga_().a.remove()
$.eM()
$.vA.q(0)
q.gdv().kM()},
ga_(){var s,r,q,p,o,n,m,l,k="flutter-view",j=this.y
if(j===$){s=$.aS().gZ()
r=v.G
q=A.an(r.document,k)
p=A.an(r.document,"flt-glass-pane")
o=A.a7(A.ab(["mode","open","delegatesFocus",!1],t.N,t.z))
o.toString
o=p.attachShadow(o)
n=A.an(r.document,"flt-scene-host")
m=A.an(r.document,"flt-text-editing-host")
l=A.an(r.document,"flt-semantics-host")
q.appendChild(p)
q.appendChild(m)
q.appendChild(l)
o.append(n)
A.tm(k,q,"flt-text-editing-stylesheet",A.aQ().gff())
A.tm("",o,"flt-internals-stylesheet",A.aQ().gff())
o=A.aQ().b
r=o==null?null:o.debugShowSemanticsNodes
if(r==null)r=!1
A.z(n.style,"pointer-events","none")
if(r)A.z(n.style,"opacity","0.3")
r=l.style
A.z(r,"position","absolute")
A.z(r,"transform-origin","0 0 0")
A.z(l.style,"transform","scale("+A.a(1/s)+")")
this.y!==$&&A.a3()
j=this.y=new A.j7(q,n,m,l)}return j},
gdv(){var s,r=this,q=r.as
if(q===$){s=A.vQ(r.a,r.ga_().f)
r.as!==$&&A.a3()
r.as=s
q=s}return q},
gfo(){var s=this.at
return s==null?this.at=this.dS():s},
dS(){var s=this.ch.eX()
return s},
i5(a){var s,r=this,q=r.ga_(),p=$.aS().gZ()
A.z(q.f.style,"transform","scale("+A.a(1/p)+")")
s=r.dS()
if(!B.ak.E(0,$.S().ga0()))$.rq()
r.at=s
r.hD(!1)
r.b.df()},
hD(a){this.ch.eW(this.at.b,a)}}
A.hd.prototype={}
A.cD.prototype={
R(){this.h3()
var s=this.CW
if(s!=null)s.R()}}
A.h2.prototype={}
A.hb.prototype={}
A.hC.prototype={}
A.qm.prototype={}
J.J.prototype={
S(a,b){return a===b},
gD(a){return A.cP(a)},
l(a){return"Instance of '"+A.fN(a)+"'"},
gM(a){return A.aB(A.qV(this))}}
J.fq.prototype={
l(a){return String(a)},
gD(a){return a?519018:218159},
gM(a){return A.aB(t.y)},
$iL:1,
$iH:1}
J.ds.prototype={
S(a,b){return null==b},
l(a){return"null"},
gD(a){return 0},
$iL:1,
$iI:1}
J.du.prototype={$ih:1}
J.bF.prototype={
gD(a){return 0},
gM(a){return B.cs},
l(a){return String(a)}}
J.fK.prototype={}
J.bw.prototype={}
J.ar.prototype={
l(a){var s=a[$.uF()]
if(s==null)s=a[$.eL()]
if(s==null)return this.h4(a)
return"JavaScript function for "+J.b2(s)}}
J.c7.prototype={
gD(a){return 0},
l(a){return String(a)}}
J.c8.prototype={
gD(a){return 0},
l(a){return String(a)}}
J.u.prototype={
eV(a,b){return new A.c_(a,A.ai(a).i("@<1>").J(b).i("c_<1,2>"))},
A(a,b){a.$flags&1&&A.Z(a,29)
a.push(b)},
b7(a,b){a.$flags&1&&A.Z(a,"removeAt",1)
if(b<0||b>=a.length)throw A.b(A.fO(b,null))
return a.splice(b,1)[0]},
dd(a,b,c){a.$flags&1&&A.Z(a,"insert",2)
if(b<0||b>a.length)throw A.b(A.fO(b,null))
a.splice(b,0,c)},
t(a,b){var s
a.$flags&1&&A.Z(a,"remove",1)
for(s=0;s<a.length;++s)if(J.B(a[s],b)){a.splice(s,1)
return!0}return!1},
dl(a,b){a.$flags&1&&A.Z(a,16)
this.eq(a,b,!0)},
eq(a,b,c){var s,r,q,p=[],o=a.length
for(s=0;s<o;++s){r=a[s]
if(!b.$1(r))p.push(r)
if(a.length!==o)throw A.b(A.a4(a))}q=p.length
if(q===o)return
this.sk(a,q)
for(s=0;s<p.length;++s)a[s]=p[s]},
P(a,b){var s
a.$flags&1&&A.Z(a,"addAll",2)
if(Array.isArray(b)){this.hk(a,b)
return}for(s=J.T(b);s.m();)a.push(s.gn())},
hk(a,b){var s,r=b.length
if(r===0)return
if(a===b)throw A.b(A.a4(a))
for(s=0;s<r;++s)a.push(b[s])},
q(a){a.$flags&1&&A.Z(a,"clear","clear")
a.length=0},
H(a,b){var s,r=a.length
for(s=0;s<r;++s){b.$1(a[s])
if(a.length!==r)throw A.b(A.a4(a))}},
ac(a,b,c){return new A.a1(a,b,A.ai(a).i("@<1>").J(c).i("a1<1,2>"))},
aG(a,b){var s,r=A.bG(a.length,"",!1,t.N)
for(s=0;s<a.length;++s)r[s]=A.a(a[s])
return r.join(b)},
c4(a){return this.aG(a,"")},
fB(a,b){return A.dW(a,0,A.eI(b,"count",t.S),A.ai(a).c)},
aa(a,b){return A.dW(a,b,null,A.ai(a).c)},
kb(a,b,c){var s,r,q=a.length
for(s=b,r=0;r<q;++r){s=c.$2(s,a[r])
if(a.length!==q)throw A.b(A.a4(a))}return s},
f3(a,b,c){return this.kb(a,b,c,t.z)},
d7(a,b,c){var s,r,q,p=a.length
for(s=0;s<p;++s){r=a[s]
if(b.$1(r))return r
if(a.length!==p)throw A.b(A.a4(a))}q=c.$0()
return q},
N(a,b){return a[b]},
gY(a){if(a.length>0)return a[0]
throw A.b(A.b5())},
gaH(a){var s=a.length
if(s>0)return a[s-1]
throw A.b(A.b5())},
b8(a,b,c){a.$flags&1&&A.Z(a,18)
A.bo(b,c,a.length)
a.splice(b,c-b)},
aU(a,b,c,d,e){var s,r,q,p,o
a.$flags&2&&A.Z(a,5)
A.bo(b,c,a.length)
s=c-b
if(s===0)return
A.aN(e,"skipCount")
if(t.j.b(d)){r=d
q=e}else{r=J.hQ(d,e).aJ(0,!1)
q=0}p=J.ap(r)
if(q+s>p.gk(r))throw A.b(A.rT())
if(q<b)for(o=s-1;o>=0;--o)a[b+o]=p.h(r,q+o)
else for(o=0;o<s;++o)a[b+o]=p.h(r,q+o)},
bS(a,b){var s,r=a.length
for(s=0;s<r;++s){if(b.$1(a[s]))return!0
if(a.length!==r)throw A.b(A.a4(a))}return!1},
dA(a,b){var s,r,q,p,o
a.$flags&2&&A.Z(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.y5()
if(s===2){r=a[0]
q=a[1]
if(b.$2(r,q)>0){a[0]=q
a[1]=r}return}p=0
if(A.ai(a).c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.d7(b,2))
if(p>0)this.iY(a,p)},
iY(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
bq(a,b){var s,r=a.length
if(0>=r)return-1
for(s=0;s<r;++s)if(J.B(a[s],b))return s
return-1},
E(a,b){var s
for(s=0;s<a.length;++s)if(J.B(a[s],b))return!0
return!1},
gC(a){return a.length===0},
gK(a){return a.length!==0},
l(a){return A.fo(a,"[","]")},
aJ(a,b){var s=A.e(a.slice(0),A.ai(a))
return s},
dn(a){return this.aJ(a,!0)},
gu(a){return new J.cx(a,a.length,A.ai(a).i("cx<1>"))},
gD(a){return A.cP(a)},
gk(a){return a.length},
sk(a,b){a.$flags&1&&A.Z(a,"set length","change the length of")
if(b<0)throw A.b(A.ae(b,0,null,"newLength",null))
if(b>a.length)A.ai(a).c.a(null)
a.length=b},
h(a,b){if(!(b>=0&&b<a.length))throw A.b(A.r2(a,b))
return a[b]},
j(a,b,c){a.$flags&2&&A.Z(a)
if(!(b>=0&&b<a.length))throw A.b(A.r2(a,b))
a[b]=c},
bx(a,b){return new A.aY(a,b.i("aY<0>"))},
dc(a,b){var s
if(0>=a.length)return-1
for(s=0;s<a.length;++s)if(b.$1(a[s]))return s
return-1},
gM(a){return A.aB(A.ai(a))},
$im:1,
$id:1,
$iv:1}
J.fp.prototype={
kT(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.fN(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.lW.prototype={}
J.cx.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s,r=this,q=r.a,p=q.length
if(r.b!==p)throw A.b(A.D(q))
s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0}}
J.c6.prototype={
a7(a,b){var s
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gc3(b)
if(this.gc3(a)===s)return 0
if(this.gc3(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gc3(a){return a===0?1/a<0:a<0},
eL(a){return Math.abs(a)},
am(a){var s
if(a>=-2147483648&&a<=2147483647)return a|0
if(isFinite(a)){s=a<0?Math.ceil(a):Math.floor(a)
return s+0}throw A.b(A.V(""+a+".toInt()"))},
k9(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw A.b(A.V(""+a+".floor()"))},
ae(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.b(A.V(""+a+".round()"))},
fw(a){if(a<0)return-Math.round(-a)
else return Math.round(a)},
T(a,b,c){if(this.a7(b,c)>0)throw A.b(A.d6(b))
if(this.a7(a,b)<0)return b
if(this.a7(a,c)>0)return c
return a},
aS(a,b){var s
if(b>20)throw A.b(A.ae(b,0,20,"fractionDigits",null))
s=a.toFixed(b)
if(a===0&&this.gc3(a))return"-"+s
return s},
cd(a,b){var s,r,q,p
if(b<2||b>36)throw A.b(A.ae(b,2,36,"radix",null))
s=a.toString(b)
if(s.charCodeAt(s.length-1)!==41)return s
r=/^([\da-z]+)(?:\.([\da-z]+))?\(e\+(\d+)\)$/.exec(s)
if(r==null)A.av(A.V("Unexpected toString result: "+s))
s=r[1]
q=+r[3]
p=r[2]
if(p!=null){s+=p
q-=p.length}return s+B.a.cl("0",q)},
l(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gD(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
ah(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
return s+b},
aC(a,b){return(a|0)===a?a/b|0:this.j8(a,b)},
j8(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.b(A.V("Result of truncating division is "+A.a(s)+": "+A.a(a)+" ~/ "+b))},
fY(a,b){if(b<0)throw A.b(A.d6(b))
return b>31?0:a<<b>>>0},
bP(a,b){var s
if(a>0)s=this.ex(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
j3(a,b){if(0>b)throw A.b(A.d6(b))
return this.ex(a,b)},
ex(a,b){return b>31?0:a>>>b},
gM(a){return A.aB(t.n)},
$il:1}
J.cF.prototype={
eL(a){return Math.abs(a)},
gM(a){return A.aB(t.S)},
$iL:1,
$if:1}
J.dt.prototype={
gM(a){return A.aB(t.i)},
$iL:1}
J.bD.prototype={
h_(a,b){var s=A.e(a.split(b),t.s)
return s},
b9(a,b,c,d){var s=A.bo(b,c,a.length)
return A.uC(a,b,s,d)},
W(a,b,c){var s
if(c<0||c>a.length)throw A.b(A.ae(c,0,a.length,null,null))
s=c+b.length
if(s>a.length)return!1
return b===a.substring(c,s)},
F(a,b){return this.W(a,b,0)},
p(a,b,c){return a.substring(b,A.bo(b,c,a.length))},
ai(a,b){return this.p(a,b,null)},
an(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(p.charCodeAt(0)===133){s=J.rX(p,1)
if(s===o)return""}else s=0
r=o-1
q=p.charCodeAt(r)===133?J.rY(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
kS(a){var s=a.trimStart()
if(s.length===0)return s
if(s.charCodeAt(0)!==133)return s
return s.substring(J.rX(s,1))},
ce(a){var s,r=a.trimEnd(),q=r.length
if(q===0)return r
s=q-1
if(r.charCodeAt(s)!==133)return r
return r.substring(0,J.rY(r,s))},
cl(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.b(B.aB)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
fi(a,b,c){var s=b-a.length
if(s<=0)return a
return this.cl(c,s)+a},
c0(a,b,c){var s
if(c<0||c>a.length)throw A.b(A.ae(c,0,a.length,null,null))
s=a.indexOf(b,c)
return s},
bq(a,b){return this.c0(a,b,0)},
E(a,b){return A.zf(a,b,0)},
a7(a,b){var s
if(a===b)s=0
else s=a<b?-1:1
return s},
l(a){return a},
gD(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gM(a){return A.aB(t.N)},
gk(a){return a.length},
$iL:1,
$ic:1}
A.bN.prototype={
gu(a){return new A.eT(J.T(this.gaj()),A.i(this).i("eT<1,2>"))},
gk(a){return J.W(this.gaj())},
gC(a){return J.rw(this.gaj())},
gK(a){return J.rx(this.gaj())},
aa(a,b){var s=A.i(this)
return A.iq(J.hQ(this.gaj(),b),s.c,s.y[1])},
N(a,b){return A.i(this).y[1].a(J.hO(this.gaj(),b))},
gY(a){return A.i(this).y[1].a(J.hP(this.gaj()))},
l(a){return J.b2(this.gaj())}}
A.eT.prototype={
m(){return this.a.m()},
gn(){return this.$ti.y[1].a(this.a.gn())}}
A.bZ.prototype={
gaj(){return this.a}}
A.ea.prototype={$im:1}
A.e3.prototype={
h(a,b){return this.$ti.y[1].a(J.b1(this.a,b))},
j(a,b,c){J.rr(this.a,b,this.$ti.c.a(c))},
sk(a,b){J.vs(this.a,b)},
A(a,b){J.cv(this.a,this.$ti.c.a(b))},
P(a,b){var s=this.$ti
J.rt(this.a,A.iq(b,s.y[1],s.c))},
b8(a,b,c){J.rz(this.a,b,c)},
$im:1,
$iv:1}
A.c_.prototype={
gaj(){return this.a}}
A.bg.prototype={
v(a,b,c){return new A.bg(this.a,this.$ti.i("@<1,2>").J(b).J(c).i("bg<1,2,3,4>"))},
h(a,b){return this.$ti.i("4?").a(this.a.h(0,b))},
j(a,b,c){var s=this.$ti
this.a.j(0,s.c.a(b),s.y[1].a(c))},
P(a,b){this.a.P(0,new A.bg(b,this.$ti.i("bg<3,4,1,2>")))},
t(a,b){return this.$ti.i("4?").a(this.a.t(0,b))},
q(a){this.a.q(0)},
H(a,b){this.a.H(0,new A.is(this,b))},
gO(){var s=this.$ti
return A.iq(this.a.gO(),s.c,s.y[2])},
gag(){var s=this.$ti
return A.iq(this.a.gag(),s.y[1],s.y[3])},
gk(a){var s=this.a
return s.gk(s)},
gC(a){var s=this.a
return s.gC(s)},
gK(a){var s=this.a
return s.gK(s)},
ga9(){return this.a.ga9().ac(0,new A.ir(this),this.$ti.i("U<3,4>"))}}
A.is.prototype={
$2(a,b){var s=this.a.$ti
this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("~(1,2)")}}
A.ir.prototype={
$1(a){var s=this.a.$ti
return new A.U(s.y[2].a(a.a),s.y[3].a(a.b),s.i("U<3,4>"))},
$S(){return this.a.$ti.i("U<3,4>(U<1,2>)")}}
A.bE.prototype={
l(a){return"LateInitializationError: "+this.a}}
A.cA.prototype={
gk(a){return this.a.length},
h(a,b){return this.a.charCodeAt(b)}}
A.q3.prototype={
$0(){return A.qk(null,t.H)},
$S:5}
A.nc.prototype={}
A.m.prototype={}
A.ac.prototype={
gu(a){var s=this
return new A.b6(s,s.gk(s),A.i(s).i("b6<ac.E>"))},
gC(a){return this.gk(this)===0},
gY(a){if(this.gk(this)===0)throw A.b(A.b5())
return this.N(0,0)},
aG(a,b){var s,r,q,p=this,o=p.gk(p)
if(b.length!==0){if(o===0)return""
s=A.a(p.N(0,0))
if(o!==p.gk(p))throw A.b(A.a4(p))
for(r=s,q=1;q<o;++q){r=r+b+A.a(p.N(0,q))
if(o!==p.gk(p))throw A.b(A.a4(p))}return r.charCodeAt(0)==0?r:r}else{for(q=0,r="";q<o;++q){r+=A.a(p.N(0,q))
if(o!==p.gk(p))throw A.b(A.a4(p))}return r.charCodeAt(0)==0?r:r}},
c4(a){return this.aG(0,"")},
ac(a,b,c){return new A.a1(this,b,A.i(this).i("@<ac.E>").J(c).i("a1<1,2>"))},
ca(a,b){var s,r,q=this,p=q.gk(q)
if(p===0)throw A.b(A.b5())
s=q.N(0,0)
for(r=1;r<p;++r){s=b.$2(s,q.N(0,r))
if(p!==q.gk(q))throw A.b(A.a4(q))}return s},
aa(a,b){return A.dW(this,b,null,A.i(this).i("ac.E"))}}
A.dV.prototype={
ghO(){var s=J.W(this.a),r=this.c
if(r==null||r>s)return s
return r},
gj5(){var s=J.W(this.a),r=this.b
if(r>s)return s
return r},
gk(a){var s,r=J.W(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
N(a,b){var s=this,r=s.gj5()+b
if(b<0||r>=s.ghO())throw A.b(A.fn(b,s.gk(0),s,null,"index"))
return J.hO(s.a,r)},
aa(a,b){var s,r,q=this
A.aN(b,"count")
s=q.b+b
r=q.c
if(r!=null&&s>=r)return new A.c3(q.$ti.i("c3<1>"))
return A.dW(q.a,s,r,q.$ti.c)},
aJ(a,b){var s,r,q,p=this,o=p.b,n=p.a,m=J.ap(n),l=m.gk(n),k=p.c
if(k!=null&&k<l)l=k
s=l-o
if(s<=0){n=J.rU(0,p.$ti.c)
return n}r=A.bG(s,m.N(n,o),!1,p.$ti.c)
for(q=1;q<s;++q){r[q]=m.N(n,o+q)
if(m.gk(n)<l)throw A.b(A.a4(p))}return r}}
A.b6.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s,r=this,q=r.a,p=J.ap(q),o=p.gk(q)
if(r.b!==o)throw A.b(A.a4(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.N(q,s);++r.c
return!0}}
A.bk.prototype={
gu(a){return new A.bH(J.T(this.a),this.b,A.i(this).i("bH<1,2>"))},
gk(a){return J.W(this.a)},
gC(a){return J.rw(this.a)},
gY(a){return this.b.$1(J.hP(this.a))},
N(a,b){return this.b.$1(J.hO(this.a,b))}}
A.c2.prototype={$im:1}
A.bH.prototype={
m(){var s=this,r=s.b
if(r.m()){s.a=s.c.$1(r.gn())
return!0}s.a=null
return!1},
gn(){var s=this.a
return s==null?this.$ti.y[1].a(s):s}}
A.a1.prototype={
gk(a){return J.W(this.a)},
N(a,b){return this.b.$1(J.hO(this.a,b))}}
A.bx.prototype={
gu(a){return new A.h4(J.T(this.a),this.b)},
ac(a,b,c){return new A.bk(this,b,this.$ti.i("@<1>").J(c).i("bk<1,2>"))}}
A.h4.prototype={
m(){var s,r
for(s=this.a,r=this.b;s.m();)if(r.$1(s.gn()))return!0
return!1},
gn(){return this.a.gn()}}
A.br.prototype={
aa(a,b){A.ia(b,"count")
A.aN(b,"count")
return new A.br(this.a,this.b+b,A.i(this).i("br<1>"))},
gu(a){var s=this.a
return new A.fT(s.gu(s),this.b)}}
A.cC.prototype={
gk(a){var s=this.a,r=s.gk(s)-this.b
if(r>=0)return r
return 0},
aa(a,b){A.ia(b,"count")
A.aN(b,"count")
return new A.cC(this.a,this.b+b,this.$ti)},
$im:1}
A.fT.prototype={
m(){var s,r
for(s=this.a,r=0;r<this.b;++r)s.m()
this.b=0
return s.m()},
gn(){return this.a.gn()}}
A.c3.prototype={
gu(a){return B.at},
gC(a){return!0},
gk(a){return 0},
gY(a){throw A.b(A.b5())},
N(a,b){throw A.b(A.ae(b,0,0,"index",null))},
ac(a,b,c){return new A.c3(c.i("c3<0>"))},
aa(a,b){A.aN(b,"count")
return this}}
A.f8.prototype={
m(){return!1},
gn(){throw A.b(A.b5())}}
A.aY.prototype={
gu(a){return new A.b8(J.T(this.a),this.$ti.i("b8<1>"))}}
A.b8.prototype={
m(){var s,r
for(s=this.a,r=this.$ti.c;s.m();)if(r.b(s.gn()))return!0
return!1},
gn(){return this.$ti.c.a(this.a.gn())}}
A.dk.prototype={
sk(a,b){throw A.b(A.V("Cannot change the length of a fixed-length list"))},
A(a,b){throw A.b(A.V("Cannot add to a fixed-length list"))},
P(a,b){throw A.b(A.V("Cannot add to a fixed-length list"))},
q(a){throw A.b(A.V("Cannot clear a fixed-length list"))},
b8(a,b,c){throw A.b(A.V("Cannot remove from a fixed-length list"))}}
A.fY.prototype={
j(a,b,c){throw A.b(A.V("Cannot modify an unmodifiable list"))},
sk(a,b){throw A.b(A.V("Cannot change the length of an unmodifiable list"))},
A(a,b){throw A.b(A.V("Cannot add to an unmodifiable list"))},
P(a,b){throw A.b(A.V("Cannot add to an unmodifiable list"))},
q(a){throw A.b(A.V("Cannot clear an unmodifiable list"))},
b8(a,b,c){throw A.b(A.V("Cannot remove from an unmodifiable list"))}}
A.cR.prototype={}
A.eE.prototype={}
A.R.prototype={$r:"+(1,2)",$s:1}
A.hr.prototype={$r:"+h,w(1,2)",$s:2}
A.cq.prototype={$r:"+(1,2,3)",$s:3}
A.el.prototype={$r:"+data,event,timeStamp(1,2,3)",$s:4}
A.em.prototype={$r:"+h,label,w(1,2,3)",$s:5}
A.en.prototype={$r:"+queue,started,target,timer(1,2,3,4)",$s:7}
A.cB.prototype={
v(a,b,c){var s=A.i(this)
return A.t3(this,s.c,s.y[1],b,c)},
gC(a){return this.gk(this)===0},
gK(a){return this.gk(this)!==0},
l(a){return A.qs(this)},
j(a,b,c){A.iz()},
t(a,b){A.iz()},
q(a){A.iz()},
P(a,b){A.iz()},
ga9(){return new A.bR(this.k6(),A.i(this).i("bR<U<1,2>>"))},
k6(){var s=this
return function(){var r=0,q=1,p=[],o,n,m
return function $async$ga9(a,b,c){if(b===1){p.push(c)
r=q}for(;;)switch(r){case 0:o=s.gO(),o=o.gu(o),n=A.i(s).i("U<1,2>")
case 2:if(!o.m()){r=3
break}m=o.gn()
r=4
return a.b=new A.U(m,s.h(0,m),n),1
case 4:r=2
break
case 3:return 0
case 1:return a.c=p.at(-1),3}}}},
$ix:1}
A.a_.prototype={
gk(a){return this.b.length},
ged(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
I(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
h(a,b){if(!this.I(b))return null
return this.b[this.a[b]]},
H(a,b){var s,r,q=this.ged(),p=this.b
for(s=q.length,r=0;r<s;++r)b.$2(q[r],p[r])},
gO(){return new A.cm(this.ged(),this.$ti.i("cm<1>"))},
gag(){return new A.cm(this.b,this.$ti.i("cm<2>"))}}
A.cm.prototype={
gk(a){return this.a.length},
gC(a){return 0===this.a.length},
gK(a){return 0!==this.a.length},
gu(a){var s=this.a
return new A.bQ(s,s.length,this.$ti.i("bQ<1>"))}}
A.bQ.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s=this,r=s.c
if(r>=s.b){s.d=null
return!1}s.d=s.a[r]
s.c=r+1
return!0}}
A.dp.prototype={
aw(){var s=this,r=s.$map
if(r==null){r=new A.c9(s.$ti.i("c9<1,2>"))
A.ur(s.a,r)
s.$map=r}return r},
I(a){return this.aw().I(a)},
h(a,b){return this.aw().h(0,b)},
H(a,b){this.aw().H(0,b)},
gO(){var s=this.aw()
return new A.ah(s,A.i(s).i("ah<1>"))},
gag(){var s=this.aw()
return new A.aU(s,A.i(s).i("aU<2>"))},
gk(a){return this.aw().a}}
A.de.prototype={}
A.bh.prototype={
gk(a){return this.b},
gC(a){return this.b===0},
gK(a){return this.b!==0},
gu(a){var s,r=this,q=r.$keys
if(q==null){q=Object.keys(r.a)
r.$keys=q}s=q
return new A.bQ(s,s.length,r.$ti.i("bQ<1>"))},
E(a,b){if(typeof b!="string")return!1
if("__proto__"===b)return!1
return this.a.hasOwnProperty(b)}}
A.dq.prototype={
gk(a){return this.a.length},
gC(a){return this.a.length===0},
gK(a){return this.a.length!==0},
gu(a){var s=this.a
return new A.bQ(s,s.length,this.$ti.i("bQ<1>"))},
aw(){var s,r,q,p,o=this,n=o.$map
if(n==null){n=new A.c9(o.$ti.i("c9<1,1>"))
for(s=o.a,r=s.length,q=0;q<s.length;s.length===r||(0,A.D)(s),++q){p=s[q]
n.j(0,p,p)}o.$map=n}return n},
E(a,b){return this.aw().I(b)}}
A.dS.prototype={}
A.nr.prototype={
ad(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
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
l(a){return"Null check operator used on a null value"}}
A.fr.prototype={
l(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.fX.prototype={
l(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.mz.prototype={
l(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.dj.prototype={}
A.ep.prototype={
l(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$iaW:1}
A.c0.prototype={
l(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.uD(r==null?"unknown":r)+"'"},
gM(a){var s=A.r0(this)
return A.aB(s==null?A.b_(this):s)},
gkZ(){return this},
$C:"$1",
$R:1,
$D:null}
A.iw.prototype={$C:"$0",$R:0}
A.ix.prototype={$C:"$2",$R:2}
A.nn.prototype={}
A.ni.prototype={
l(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.uD(s)+"'"}}
A.db.prototype={
S(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.db))return!1
return this.$_target===b.$_target&&this.a===b.a},
gD(a){return(A.eK(this.a)^A.cP(this.$_target))>>>0},
l(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.fN(this.a)+"'")}}
A.fS.prototype={
l(a){return"RuntimeError: "+this.a}}
A.aM.prototype={
gk(a){return this.a},
gC(a){return this.a===0},
gK(a){return this.a!==0},
gO(){return new A.ah(this,A.i(this).i("ah<1>"))},
gag(){return new A.aU(this,A.i(this).i("aU<2>"))},
ga9(){return new A.dx(this,A.i(this).i("dx<1,2>"))},
I(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.kg(a)},
kg(a){var s=this.d
if(s==null)return!1
return this.bt(s[this.bs(a)],a)>=0},
jB(a){return new A.ah(this,A.i(this).i("ah<1>")).bS(0,new A.lY(this,a))},
P(a,b){b.H(0,new A.lX(this))},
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
s=q[this.bs(a)]
r=this.bt(s,a)
if(r<0)return null
return s[r].b},
j(a,b,c){var s,r,q=this
if(typeof b=="string"){s=q.b
q.dH(s==null?q.b=q.cJ():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=q.c
q.dH(r==null?q.c=q.cJ():r,b,c)}else q.kj(b,c)},
kj(a,b){var s,r,q,p=this,o=p.d
if(o==null)o=p.d=p.cJ()
s=p.bs(a)
r=o[s]
if(r==null)o[s]=[p.cK(a,b)]
else{q=p.bt(r,a)
if(q>=0)r[q].b=b
else r.push(p.cK(a,b))}},
aI(a,b){var s,r,q=this
if(q.I(a)){s=q.h(0,a)
return s==null?A.i(q).y[1].a(s):s}r=b.$0()
q.j(0,a,r)
return r},
t(a,b){var s=this
if(typeof b=="string")return s.en(s.b,b)
else if(typeof b=="number"&&(b&0x3fffffff)===b)return s.en(s.c,b)
else return s.ki(b)},
ki(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=o.bs(a)
r=n[s]
q=o.bt(r,a)
if(q<0)return null
p=r.splice(q,1)[0]
o.eG(p)
if(r.length===0)delete n[s]
return p.b},
q(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.cI()}},
H(a,b){var s=this,r=s.e,q=s.r
while(r!=null){b.$2(r.a,r.b)
if(q!==s.r)throw A.b(A.a4(s))
r=r.c}},
dH(a,b,c){var s=a[b]
if(s==null)a[b]=this.cK(b,c)
else s.b=c},
en(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.eG(s)
delete a[b]
return s.b},
cI(){this.r=this.r+1&1073741823},
cK(a,b){var s,r=this,q=new A.mi(a,b)
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.d=s
r.f=s.c=q}++r.a
r.cI()
return q},
eG(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.cI()},
bs(a){return J.aC(a)&1073741823},
bt(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.B(a[r].a,b))return r
return-1},
l(a){return A.qs(this)},
cJ(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s}}
A.lY.prototype={
$1(a){return J.B(this.a.h(0,a),this.b)},
$S(){return A.i(this.a).i("H(1)")}}
A.lX.prototype={
$2(a,b){this.a.j(0,a,b)},
$S(){return A.i(this.a).i("~(1,2)")}}
A.mi.prototype={}
A.ah.prototype={
gk(a){return this.a.a},
gC(a){return this.a.a===0},
gu(a){var s=this.a
return new A.dy(s,s.r,s.e)}}
A.dy.prototype={
gn(){return this.d},
m(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.a4(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}}}
A.aU.prototype={
gk(a){return this.a.a},
gC(a){return this.a.a===0},
gu(a){var s=this.a
return new A.cG(s,s.r,s.e)}}
A.cG.prototype={
gn(){return this.d},
m(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.a4(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.b
r.c=s.c
return!0}}}
A.dx.prototype={
gk(a){return this.a.a},
gC(a){return this.a.a===0},
gu(a){var s=this.a
return new A.fu(s,s.r,s.e,this.$ti.i("fu<1,2>"))}}
A.fu.prototype={
gn(){var s=this.d
s.toString
return s},
m(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.a4(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.U(s.a,s.b,r.$ti.i("U<1,2>"))
r.c=s.c
return!0}}}
A.c9.prototype={
bs(a){return A.yI(a)&1073741823},
bt(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.B(a[r].a,b))return r
return-1}}
A.pR.prototype={
$1(a){return this.a(a)},
$S:33}
A.pS.prototype={
$2(a,b){return this.a(a,b)},
$S:60}
A.pT.prototype={
$1(a){return this.a(a)},
$S:34}
A.cZ.prototype={
gM(a){return A.aB(this.e6())},
e6(){return A.yS(this.$r,this.bI())},
l(a){return this.eE(!1)},
eE(a){var s,r,q,p,o,n=this.hS(),m=this.bI(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
o=m[q]
l=a?l+A.te(o):l+A.a(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
hS(){var s,r=this.$s
while($.oz.length<=r)$.oz.push(null)
s=$.oz[r]
if(s==null){s=this.hC()
$.oz[r]=s}return s},
hC(){var s,r,q,p=this.$r,o=p.indexOf("("),n=p.substring(1,o),m=p.substring(o),l=m==="()"?0:m.replace(/[^,]/g,"").length+1,k=A.e(new Array(l),t.G)
for(s=0;s<l;++s)k[s]=s
if(n!==""){r=n.split(",")
s=r.length
for(q=l;s>0;){--q;--s
k[q]=r[s]}}return A.qr(k,t.K)}}
A.ho.prototype={
bI(){return[this.a,this.b]},
S(a,b){if(b==null)return!1
return b instanceof A.ho&&this.$s===b.$s&&J.B(this.a,b.a)&&J.B(this.b,b.b)},
gD(a){return A.bI(this.$s,this.a,this.b,B.i)}}
A.hp.prototype={
bI(){return[this.a,this.b,this.c]},
S(a,b){var s=this
if(b==null)return!1
return b instanceof A.hp&&s.$s===b.$s&&J.B(s.a,b.a)&&J.B(s.b,b.b)&&J.B(s.c,b.c)},
gD(a){var s=this
return A.bI(s.$s,s.a,s.b,s.c)}}
A.hq.prototype={
bI(){return this.a},
S(a,b){if(b==null)return!1
return b instanceof A.hq&&this.$s===b.$s&&A.x7(this.a,b.a)},
gD(a){return A.bI(this.$s,A.wn(this.a),B.i,B.i)}}
A.lV.prototype={
l(a){return"RegExp/"+this.a+"/"+this.b.flags},
giv(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.rZ(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
aQ(a){var s=this.b.exec(a)
if(s==null)return null
return new A.eg(s)},
jp(a,b,c){var s=b.length
if(c>s)throw A.b(A.ae(c,0,s,null,null))
return new A.h5(this,b,c)},
eO(a,b){return this.jp(0,b,0)},
hQ(a,b){var s,r=this.giv()
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.eg(s)}}
A.eg.prototype={
gk5(){var s=this.b
return s.index+s[0].length},
V(a){return this.b[a]},
h(a,b){return this.b[b]},
$idF:1,
$ifQ:1}
A.h5.prototype={
gu(a){return new A.h6(this.a,this.b,this.c)}}
A.h6.prototype={
gn(){var s=this.d
return s==null?t.F.a(s):s},
m(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.hQ(l,s)
if(p!=null){m.d=p
o=p.gk5()
if(p.b.index===o){s=!1
if(q.b.unicode){q=m.c
n=q+1
if(n<r){r=l.charCodeAt(q)
if(r>=55296&&r<=56319){s=l.charCodeAt(n)
s=s>=56320&&s<=57343}}}o=(s?o+1:o)+1}m.c=o
return!0}}m.b=m.d=null
return!1}}
A.fV.prototype={
h(a,b){if(b!==0)throw A.b(A.fO(b,null))
return this.c},
V(a){if(a!==0)A.av(A.fO(a,null))
return this.c},
$idF:1}
A.qL.prototype={
m(){var s,r,q=this,p=q.c,o=q.b,n=o.length,m=q.a,l=m.length
if(p+n>l){q.d=null
return!1}s=m.indexOf(o,p)
if(s<0){q.c=l+1
q.d=null
return!1}r=s+n
q.d=new A.fV(s,o)
q.c=r===q.c?r+1:r
return!0},
gn(){var s=this.d
s.toString
return s}}
A.h9.prototype={
aN(){var s=this.b
if(s===this)throw A.b(new A.bE("Local '"+this.a+"' has not been initialized."))
return s},
ab(){var s=this.b
if(s===this)throw A.b(A.qp(this.a))
return s},
sd6(a){var s=this
if(s.b!==s)throw A.b(new A.bE("Local '"+s.a+"' has already been initialized."))
s.b=a}}
A.cJ.prototype={
gM(a){return B.cl},
bU(a,b,c){A.p5(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
eR(a){return this.bU(a,0,null)},
bT(a,b,c){var s
A.p5(a,b,c)
s=new DataView(a,b)
return s},
eP(a){return this.bT(a,0,null)},
$iL:1,
$ibf:1}
A.cI.prototype={$icI:1}
A.dI.prototype={
gaO(a){if(((a.$flags|0)&2)!==0)return new A.hz(a.buffer)
else return a.buffer},
ii(a,b,c,d){var s=A.ae(b,0,c,d,null)
throw A.b(s)},
dN(a,b,c,d){if(b>>>0!==b||b>c)this.ii(a,b,c,d)}}
A.hz.prototype={
bU(a,b,c){var s=A.wl(this.a,b,c)
s.$flags=3
return s},
eR(a){return this.bU(0,0,null)},
bT(a,b,c){var s=A.wh(this.a,b,c)
s.$flags=3
return s},
eP(a){return this.bT(0,0,null)},
$ibf:1}
A.dG.prototype={
gM(a){return B.cm},
$iL:1,
$ieS:1}
A.cK.prototype={
gk(a){return a.length},
j1(a,b,c,d,e){var s,r,q=a.length
this.dN(a,b,q,"start")
this.dN(a,c,q,"end")
if(b>c)throw A.b(A.ae(b,0,c,null,null))
s=c-b
if(e<0)throw A.b(A.ax(e,null))
r=d.length
if(r-e<s)throw A.b(A.b7("Not enough elements"))
if(e!==0||r!==s)d=d.subarray(e,e+s)
a.set(d,b)},
$iaF:1}
A.dH.prototype={
h(a,b){A.bz(b,a,a.length)
return a[b]},
j(a,b,c){a.$flags&2&&A.Z(a)
A.bz(b,a,a.length)
a[b]=c},
$im:1,
$id:1,
$iv:1}
A.aG.prototype={
j(a,b,c){a.$flags&2&&A.Z(a)
A.bz(b,a,a.length)
a[b]=c},
aU(a,b,c,d,e){a.$flags&2&&A.Z(a,5)
if(t.eB.b(d)){this.j1(a,b,c,d,e)
return}this.h5(a,b,c,d,e)},
$im:1,
$id:1,
$iv:1}
A.fx.prototype={
gM(a){return B.cn},
$iL:1,
$ilB:1}
A.fy.prototype={
gM(a){return B.co},
$iL:1,
$ilC:1}
A.fz.prototype={
gM(a){return B.cp},
h(a,b){A.bz(b,a,a.length)
return a[b]},
$iL:1,
$ilQ:1}
A.fA.prototype={
gM(a){return B.cq},
h(a,b){A.bz(b,a,a.length)
return a[b]},
$iL:1,
$ilR:1}
A.fB.prototype={
gM(a){return B.cr},
h(a,b){A.bz(b,a,a.length)
return a[b]},
$iL:1,
$ilS:1}
A.dJ.prototype={
gM(a){return B.cu},
h(a,b){A.bz(b,a,a.length)
return a[b]},
$iL:1,
$int:1}
A.fC.prototype={
gM(a){return B.cv},
h(a,b){A.bz(b,a,a.length)
return a[b]},
$iL:1,
$inu:1}
A.dK.prototype={
gM(a){return B.cw},
gk(a){return a.length},
h(a,b){A.bz(b,a,a.length)
return a[b]},
$iL:1,
$inv:1}
A.bl.prototype={
gM(a){return B.cx},
gk(a){return a.length},
h(a,b){A.bz(b,a,a.length)
return a[b]},
bb(a,b,c){return new Uint8Array(a.subarray(b,A.xN(b,c,a.length)))},
$iL:1,
$ibl:1,
$inw:1}
A.eh.prototype={}
A.ei.prototype={}
A.ej.prototype={}
A.ek.prototype={}
A.aV.prototype={
i(a){return A.ey(v.typeUniverse,this,a)},
J(a){return A.tL(v.typeUniverse,this,a)}}
A.hf.prototype={}
A.et.prototype={
l(a){return A.aI(this.a,null)},
$itp:1}
A.he.prototype={
l(a){return this.a}}
A.eu.prototype={$ibu:1}
A.oG.prototype={
fp(){var s=this.c
this.c=s+1
return this.a.charCodeAt(s)-$.vc()},
kH(){var s=this.c
this.c=s+1
return this.a.charCodeAt(s)},
kG(){var s=A.as(this.kH())
if(s===$.vj())return"Dead"
else return s}}
A.oH.prototype={
$1(a){return new A.U(a.b.charCodeAt(0),a.a,t.a9)},
$S:62}
A.dC.prototype={
fS(a,b,c){var s,r,q,p=this.a.h(0,a),o=p==null?null:p.h(0,b)
if(o===255)return c
if(o==null){p=a==null
if((p?"":a).length===0)s=(b==null?"":b).length===0
else s=!1
if(s)return null
p=p?"":a
r=A.yZ(p,b==null?"":b)
if(r!=null)return r
q=A.xM(b)
if(q!=null)return q}return o}}
A.nL.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:9}
A.nK.prototype={
$1(a){var s,r
this.a.a=a
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:64}
A.nM.prototype={
$0(){this.a.$0()},
$S:35}
A.nN.prototype={
$0(){this.a.$0()},
$S:35}
A.hx.prototype={
hf(a,b){if(self.setTimeout!=null)this.b=self.setTimeout(A.d7(new A.oK(this,b),0),a)
else throw A.b(A.V("`setTimeout()` not found."))},
a6(){if(self.setTimeout!=null){var s=this.b
if(s==null)return
self.clearTimeout(s)
this.b=null}else throw A.b(A.V("Canceling a timer."))},
$ito:1}
A.oK.prototype={
$0(){this.a.b=null
this.b.$0()},
$S:1}
A.e0.prototype={
aD(a){var s,r=this
if(a==null)a=r.$ti.c.a(a)
if(!r.b)r.a.aK(a)
else{s=r.a
if(r.$ti.i("M<1>").b(a))s.dM(a)
else s.bH(a)}},
bW(){return this.aD(null)},
d_(a,b){var s=this.a
if(this.b)s.aq(new A.am(a,b))
else s.bE(new A.am(a,b))},
$ieY:1}
A.p_.prototype={
$1(a){return this.a.$2(0,a)},
$S:21}
A.p0.prototype={
$2(a,b){this.a.$2(1,new A.dj(a,b))},
$S:67}
A.pD.prototype={
$2(a,b){this.a(a,b)},
$S:68}
A.d_.prototype={
gn(){return this.b},
iZ(a,b){var s,r,q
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
o.d=null}q=o.iZ(m,n)
if(1===q)return!0
if(0===q){o.b=null
p=o.e
if(p==null||p.length===0){o.a=A.tG
return!1}o.a=p.pop()
m=0
n=null
continue}if(2===q){m=0
n=null
continue}if(3===q){n=o.c
o.c=null
p=o.e
if(p==null||p.length===0){o.b=null
o.a=A.tG
throw n
return!1}o.a=p.pop()
m=1
continue}throw A.b(A.b7("sync*"))}return!1},
l0(a){var s,r,q=this
if(a instanceof A.bR){s=a.a()
r=q.e
if(r==null)r=q.e=[]
r.push(q.a)
q.a=s
return 2}else{q.d=J.T(a)
return 2}}}
A.bR.prototype={
gu(a){return new A.d_(this.a())}}
A.am.prototype={
l(a){return A.a(this.a)},
$iK:1,
gba(){return this.b}}
A.Y.prototype={}
A.cU.prototype={
cL(){},
cM(){}}
A.ch.prototype={
gbh(){return this.c<4},
eo(a){var s=a.CW,r=a.ch
if(s==null)this.d=r
else s.ch=r
if(r==null)this.e=s
else r.CW=s
a.CW=a
a.ch=a},
j7(a,b,c,d){var s,r,q,p,o,n,m=this
if((m.c&4)!==0){s=new A.cW($.A)
A.uB(s.giA())
if(c!=null)s.c=c
return s}s=$.A
r=d?1:0
q=b!=null?32:0
A.wW(s,b)
p=c==null?A.yE():c
o=new A.cU(m,a,p,s,r|q,A.i(m).i("cU<1>"))
o.CW=o
o.ch=o
o.ay=m.c&1
n=m.e
m.e=o
o.ch=null
o.CW=n
if(n==null)m.d=o
else n.ch=o
if(m.d===o)A.uf(m.a)
return o},
iU(a){var s,r=this
A.i(r).i("cU<1>").a(a)
if(a.ch===a)return null
s=a.ay
if((s&2)!==0)a.ay=s|4
else{r.eo(a)
if((r.c&2)===0&&r.d==null)r.cp()}return null},
bc(){if((this.c&4)!==0)return new A.bs("Cannot add new events after calling close")
return new A.bs("Cannot add new events while doing an addStream")},
A(a,b){if(!this.gbh())throw A.b(this.bc())
this.b_(b)},
B(){var s,r,q=this
if((q.c&4)!==0){s=q.r
s.toString
return s}if(!q.gbh())throw A.b(q.bc())
q.c|=4
r=q.r
if(r==null)r=q.r=new A.F($.A,t.D)
q.bl()
return r},
e2(a){var s,r,q,p=this,o=p.c
if((o&2)!==0)throw A.b(A.b7(u.r))
s=p.d
if(s==null)return
r=o&1
p.c=o^3
while(s!=null){o=s.ay
if((o&1)===r){s.ay=o|2
a.$1(s)
o=s.ay^=1
q=s.ch
if((o&4)!==0)p.eo(s)
s.ay&=4294967293
s=q}else s=s.ch}p.c&=4294967293
if(p.d==null)p.cp()},
cp(){if((this.c&4)!==0){var s=this.r
if((s.a&30)===0)s.aK(null)}A.uf(this.b)}}
A.es.prototype={
gbh(){return A.ch.prototype.gbh.call(this)&&(this.c&2)===0},
bc(){if((this.c&2)!==0)return new A.bs(u.r)
return this.h7()},
b_(a){var s=this,r=s.d
if(r==null)return
if(r===s.e){s.c|=2
r.dF(a)
s.c&=4294967293
if(s.d==null)s.cp()
return}s.e2(new A.oI(s,a))},
bl(){var s=this
if(s.d!=null)s.e2(new A.oJ(s))
else s.r.aK(null)}}
A.oI.prototype={
$1(a){a.dF(this.b)},
$S(){return this.a.$ti.i("~(by<1>)")}}
A.oJ.prototype={
$1(a){a.hx()},
$S(){return this.a.$ti.i("~(by<1>)")}}
A.e1.prototype={
b_(a){var s
for(s=this.d;s!=null;s=s.ch)s.bD(new A.e8(a))},
bl(){var s=this.d
if(s!=null)for(;s!=null;s=s.ch)s.bD(B.X)
else this.r.aK(null)}}
A.lI.prototype={
$0(){var s,r,q,p,o,n,m=this,l=m.a
if(l==null){m.c.a(null)
m.b.cu(null)}else{s=null
try{s=l.$0()}catch(p){r=A.N(p)
q=A.aK(p)
l=r
o=q
n=A.qW(l,o)
l=new A.am(l,o)
m.b.aq(l)
return}m.b.cu(s)}},
$S:1}
A.lK.prototype={
$2(a,b){var s=this,r=s.a,q=--r.b
if(r.a!=null){r.a=null
r.d=a
r.c=b
if(q===0||s.c)s.d.aq(new A.am(a,b))}else if(q===0&&!s.c){q=r.d
q.toString
r=r.c
r.toString
s.d.aq(new A.am(q,r))}},
$S:22}
A.lJ.prototype={
$1(a){var s,r,q,p,o,n,m=this,l=m.a,k=--l.b,j=l.a
if(j!=null){J.rr(j,m.b,a)
if(J.B(k,0)){l=m.d
s=A.e([],l.i("u<0>"))
for(q=j,p=q.length,o=0;o<q.length;q.length===p||(0,A.D)(q),++o){r=q[o]
n=r
if(n==null)n=l.a(n)
J.cv(s,n)}m.c.bH(s)}}else if(J.B(k,0)&&!m.f){s=l.d
s.toString
l=l.c
l.toString
m.c.aq(new A.am(s,l))}},
$S(){return this.d.i("I(0)")}}
A.e5.prototype={
d_(a,b){var s=this.a
if((s.a&30)!==0)throw A.b(A.b7("Future already completed"))
s.bE(A.y4(a,b))},
aE(a){return this.d_(a,null)},
$ieY:1}
A.aA.prototype={
aD(a){var s=this.a
if((s.a&30)!==0)throw A.b(A.b7("Future already completed"))
s.aK(a)},
bW(){return this.aD(null)}}
A.bP.prototype={
kr(a){if((this.c&15)!==6)return!0
return this.b.b.cc(this.d,a.a)},
kd(a){var s,r=this.e,q=null,p=a.a,o=this.b.b
if(t.W.b(r))q=o.fA(r,p,a.b)
else q=o.cc(r,p)
try{p=q
return p}catch(s){if(t.eK.b(A.N(s))){if((this.c&1)!==0)throw A.b(A.ax("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.b(A.ax("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.F.prototype={
bw(a,b,c){var s,r,q=$.A
if(q===B.j){if(b!=null&&!t.W.b(b)&&!t.bI.b(b))throw A.b(A.cw(b,"onError",u.l))}else if(b!=null)b=A.ub(b,q)
s=new A.F(q,c.i("F<0>"))
r=b==null?1:3
this.bC(new A.bP(s,r,a,b,this.$ti.i("@<1>").J(c).i("bP<1,2>")))
return s},
af(a,b){return this.bw(a,null,b)},
eD(a,b,c){var s=new A.F($.A,c.i("F<0>"))
this.bC(new A.bP(s,19,a,b,this.$ti.i("@<1>").J(c).i("bP<1,2>")))
return s},
bV(a){var s=this.$ti,r=$.A,q=new A.F(r,s)
if(r!==B.j)a=A.ub(a,r)
this.bC(new A.bP(q,2,null,a,s.i("bP<1,1>")))
return q},
j0(a){this.a=this.a&1|16
this.c=a},
bF(a){this.a=a.a&30|this.a&1
this.c=a.c},
bC(a){var s=this,r=s.a
if(r<=3){a.a=s.c
s.c=a}else{if((r&4)!==0){r=s.c
if((r.a&24)===0){r.bC(a)
return}s.bF(r)}A.d3(null,null,s.b,new A.o1(s,a))}},
el(a){var s,r,q,p,o,n=this,m={}
m.a=a
if(a==null)return
s=n.a
if(s<=3){r=n.c
n.c=a
if(r!=null){q=a.a
for(p=a;q!=null;p=q,q=o)o=q.a
p.a=r}}else{if((s&4)!==0){s=n.c
if((s.a&24)===0){s.el(a)
return}n.bF(s)}m.a=n.bO(a)
A.d3(null,null,n.b,new A.o6(m,n))}},
bj(){var s=this.c
this.c=null
return this.bO(s)},
bO(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
cu(a){var s,r=this
if(r.$ti.i("M<1>").b(a))A.o4(a,r,!0)
else{s=r.bj()
r.a=8
r.c=a
A.ck(r,s)}},
bH(a){var s=this,r=s.bj()
s.a=8
s.c=a
A.ck(s,r)},
hB(a){var s,r,q=this
if((a.a&16)!==0){s=q.b===a.b
s=!(s||s)}else s=!1
if(s)return
r=q.bj()
q.bF(a)
A.ck(q,r)},
aq(a){var s=this.bj()
this.j0(a)
A.ck(this,s)},
hA(a,b){this.aq(new A.am(a,b))},
aK(a){if(this.$ti.i("M<1>").b(a)){this.dM(a)
return}this.hr(a)},
hr(a){this.a^=2
A.d3(null,null,this.b,new A.o3(this,a))},
dM(a){A.o4(a,this,!1)
return},
bE(a){this.a^=2
A.d3(null,null,this.b,new A.o2(this,a))},
$iM:1}
A.o1.prototype={
$0(){A.ck(this.a,this.b)},
$S:1}
A.o6.prototype={
$0(){A.ck(this.b,this.a.a)},
$S:1}
A.o5.prototype={
$0(){A.o4(this.a.a,this.b,!0)},
$S:1}
A.o3.prototype={
$0(){this.a.bH(this.b)},
$S:1}
A.o2.prototype={
$0(){this.a.aq(this.b)},
$S:1}
A.o9.prototype={
$0(){var s,r,q,p,o,n,m,l,k=this,j=null
try{q=k.a.a
j=q.b.b.fz(q.d)}catch(p){s=A.N(p)
r=A.aK(p)
if(k.c&&k.b.a.c.a===s){q=k.a
q.c=k.b.a.c}else{q=s
o=r
if(o==null)o=A.ic(q)
n=k.a
n.c=new A.am(q,o)
q=n}q.b=!0
return}if(j instanceof A.F&&(j.a&24)!==0){if((j.a&16)!==0){q=k.a
q.c=j.c
q.b=!0}return}if(j instanceof A.F){m=k.b.a
l=new A.F(m.b,m.$ti)
j.bw(new A.oa(l,m),new A.ob(l),t.H)
q=k.a
q.c=l
q.b=!1}},
$S:1}
A.oa.prototype={
$1(a){this.a.hB(this.b)},
$S:9}
A.ob.prototype={
$2(a,b){this.a.aq(new A.am(a,b))},
$S:25}
A.o8.prototype={
$0(){var s,r,q,p,o,n
try{q=this.a
p=q.a
q.c=p.b.b.cc(p.d,this.b)}catch(o){s=A.N(o)
r=A.aK(o)
q=s
p=r
if(p==null)p=A.ic(q)
n=this.a
n.c=new A.am(q,p)
n.b=!0}},
$S:1}
A.o7.prototype={
$0(){var s,r,q,p,o,n,m,l=this
try{s=l.a.a.c
p=l.b
if(p.a.kr(s)&&p.a.e!=null){p.c=p.a.kd(s)
p.b=!1}}catch(o){r=A.N(o)
q=A.aK(o)
p=l.a.a.c
if(p.a===r){n=l.b
n.c=p
p=n}else{p=r
n=q
if(n==null)n=A.ic(p)
m=l.b
m.c=new A.am(p,n)
p=m}p.b=!0}},
$S:1}
A.h7.prototype={}
A.cQ.prototype={
gk(a){var s={},r=new A.F($.A,t.fJ)
s.a=0
this.fe(new A.nj(s,this),!0,new A.nk(s,r),r.ghz())
return r}}
A.nj.prototype={
$1(a){++this.a.a},
$S(){return A.i(this.b).i("~(1)")}}
A.nk.prototype={
$0(){this.b.cu(this.a.a)},
$S:1}
A.e6.prototype={
gD(a){return(A.cP(this.a)^892482866)>>>0},
S(a,b){if(b==null)return!1
if(this===b)return!0
return b instanceof A.Y&&b.a===this.a}}
A.e7.prototype={
eg(){return this.w.iU(this)},
cL(){},
cM(){}}
A.by.prototype={
a6(){if(((this.e&=4294967279)&8)===0)this.dL()
var s=$.rd()
return s},
dL(){var s,r=this,q=r.e|=8
if((q&128)!==0){s=r.r
if(s.a===1)s.a=3}if((q&64)===0)r.r=null
r.f=r.eg()},
dF(a){var s=this.e
if((s&8)!==0)return
if(s<64)this.b_(a)
else this.bD(new A.e8(a))},
hx(){var s=this,r=s.e
if((r&8)!==0)return
r|=2
s.e=r
if(r<64)s.bl()
else s.bD(B.X)},
cL(){},
cM(){},
eg(){return null},
bD(a){var s,r,q=this,p=q.r
if(p==null)p=q.r=new A.hn()
s=p.c
if(s==null)p.b=p.c=a
else{s.sbu(a)
p.c=a}r=q.e
if((r&128)===0){r|=128
q.e=r
if(r<256)p.du(q)}},
b_(a){var s=this,r=s.e
s.e=r|64
s.d.dm(s.a,a)
s.e&=4294967231
s.hw((r&4)!==0)},
bl(){this.dL()
this.e|=16
new A.nV(this).$0()},
hw(a){var s,r,q=this,p=q.e
if((p&128)!==0&&q.r.c==null){p=q.e=p&4294967167
s=!1
if((p&4)!==0)if(p<256){s=q.r
s=s==null?null:s.c==null
s=s!==!1}if(s){p&=4294967291
q.e=p}}for(;;a=r){if((p&8)!==0){q.r=null
return}r=(p&4)!==0
if(a===r)break
q.e=p^64
if(r)q.cL()
else q.cM()
p=q.e&=4294967231}if((p&128)!==0&&p<256)q.r.du(q)},
$ibL:1}
A.nV.prototype={
$0(){var s=this.a,r=s.e
if((r&16)===0)return
s.e=r|74
s.d.cb(s.c)
s.e&=4294967231},
$S:1}
A.eq.prototype={
fe(a,b,c,d){return this.a.j7(a,d,c,b===!0)},
ak(a){return this.fe(a,null,null,null)}}
A.hc.prototype={
gbu(){return this.a},
sbu(a){return this.a=a}}
A.e8.prototype={
fm(a){a.b_(this.b)}}
A.nY.prototype={
fm(a){a.bl()},
gbu(){return null},
sbu(a){throw A.b(A.b7("No events after a done."))}}
A.hn.prototype={
du(a){var s=this,r=s.a
if(r===1)return
if(r>=1){s.a=1
return}A.uB(new A.oo(s,a))
s.a=1}}
A.oo.prototype={
$0(){var s,r,q=this.a,p=q.a
q.a=0
if(p===3)return
s=q.b
r=s.gbu()
q.b=r
if(r==null)q.c=null
s.fm(this.b)},
$S:1}
A.cW.prototype={
a6(){this.a=-1
this.c=null
return $.rd()},
iB(){var s,r=this,q=r.a-1
if(q===0){r.a=-1
s=r.c
if(s!=null){r.c=null
r.b.cb(s)}}else r.a=q},
$ibL:1}
A.hv.prototype={}
A.oX.prototype={}
A.oA.prototype={
cb(a){var s,r,q
try{if(B.j===$.A){a.$0()
return}A.uc(null,null,this,a)}catch(q){s=A.N(q)
r=A.aK(q)
A.hH(s,r)}},
kQ(a,b){var s,r,q
try{if(B.j===$.A){a.$1(b)
return}A.ud(null,null,this,a,b)}catch(q){s=A.N(q)
r=A.aK(q)
A.hH(s,r)}},
dm(a,b){return this.kQ(a,b,t.z)},
eT(a,b,c){return new A.oE(this,a,c,b)},
jw(a,b,c,d){return new A.oB(this,a,c,d,b)},
cY(a){return new A.oC(this,a)},
jx(a,b){return new A.oD(this,a,b)},
kN(a){if($.A===B.j)return a.$0()
return A.uc(null,null,this,a)},
fz(a){return this.kN(a,t.z)},
kP(a,b){if($.A===B.j)return a.$1(b)
return A.ud(null,null,this,a,b)},
cc(a,b){var s=t.z
return this.kP(a,b,s,s)},
kO(a,b,c){if($.A===B.j)return a.$2(b,c)
return A.yo(null,null,this,a,b,c)},
fA(a,b,c){var s=t.z
return this.kO(a,b,c,s,s,s)},
kJ(a){return a},
dk(a){var s=t.z
return this.kJ(a,s,s,s)}}
A.oE.prototype={
$1(a){return this.a.cc(this.b,a)},
$S(){return this.d.i("@<0>").J(this.c).i("1(2)")}}
A.oB.prototype={
$2(a,b){return this.a.fA(this.b,a,b)},
$S(){return this.e.i("@<0>").J(this.c).J(this.d).i("1(2,3)")}}
A.oC.prototype={
$0(){return this.a.cb(this.b)},
$S:1}
A.oD.prototype={
$1(a){return this.a.dm(this.b,a)},
$S(){return this.c.i("~(0)")}}
A.pz.prototype={
$0(){A.vT(this.a,this.b)},
$S:1}
A.ec.prototype={
gk(a){return this.a},
gC(a){return this.a===0},
gK(a){return this.a!==0},
gO(){return new A.cl(this,this.$ti.i("cl<1>"))},
gag(){var s=this.$ti
return A.ad(new A.cl(this,s.i("cl<1>")),new A.of(this),s.c,s.y[1])},
I(a){var s,r
if(typeof a=="string"&&a!=="__proto__"){s=this.b
return s==null?!1:s[a]!=null}else if(typeof a=="number"&&(a&1073741823)===a){r=this.c
return r==null?!1:r[a]!=null}else return this.hG(a)},
hG(a){var s=this.d
if(s==null)return!1
return this.av(this.e4(s,a),a)>=0},
P(a,b){b.H(0,new A.oe(this))},
h(a,b){var s,r,q
if(typeof b=="string"&&b!=="__proto__"){s=this.b
r=s==null?null:A.qH(s,b)
return r}else if(typeof b=="number"&&(b&1073741823)===b){q=this.c
r=q==null?null:A.qH(q,b)
return r}else return this.i0(b)},
i0(a){var s,r,q=this.d
if(q==null)return null
s=this.e4(q,a)
r=this.av(s,a)
return r<0?null:s[r+1]},
j(a,b,c){var s,r,q,p,o,n,m=this
if(typeof b=="string"&&b!=="__proto__"){s=m.b
m.dP(s==null?m.b=A.qI():s,b,c)}else if(typeof b=="number"&&(b&1073741823)===b){r=m.c
m.dP(r==null?m.c=A.qI():r,b,c)}else{q=m.d
if(q==null)q=m.d=A.qI()
p=A.eK(b)&1073741823
o=q[p]
if(o==null){A.qJ(q,p,[b,c]);++m.a
m.e=null}else{n=m.av(o,b)
if(n>=0)o[n+1]=c
else{o.push(b,c);++m.a
m.e=null}}}},
t(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.bd(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.bd(s.c,b)
else return s.cQ(b)},
cQ(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=A.eK(a)&1073741823
r=n[s]
q=o.av(r,a)
if(q<0)return null;--o.a
o.e=null
p=r.splice(q,2)[1]
if(0===r.length)delete n[s]
return p},
q(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=null
s.a=0}},
H(a,b){var s,r,q,p,o,n=this,m=n.dR()
for(s=m.length,r=n.$ti.y[1],q=0;q<s;++q){p=m[q]
o=n.h(0,p)
b.$2(p,o==null?r.a(o):o)
if(m!==n.e)throw A.b(A.a4(n))}},
dR(){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.e
if(h!=null)return h
h=A.bG(i.a,null,!1,t.z)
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
dP(a,b,c){if(a[b]==null){++this.a
this.e=null}A.qJ(a,b,c)},
bd(a,b){var s
if(a!=null&&a[b]!=null){s=A.qH(a,b)
delete a[b];--this.a
this.e=null
return s}else return null},
e4(a,b){return a[A.eK(b)&1073741823]}}
A.of.prototype={
$1(a){var s=this.a,r=s.h(0,a)
return r==null?s.$ti.y[1].a(r):r},
$S(){return this.a.$ti.i("2(1)")}}
A.oe.prototype={
$2(a,b){this.a.j(0,a,b)},
$S(){return this.a.$ti.i("~(1,2)")}}
A.ed.prototype={
av(a,b){var s,r,q
if(a==null)return-1
s=a.length
for(r=0;r<s;r+=2){q=a[r]
if(q==null?b==null:q===b)return r}return-1}}
A.cl.prototype={
gk(a){return this.a.a},
gC(a){return this.a.a===0},
gK(a){return this.a.a!==0},
gu(a){var s=this.a
return new A.hh(s,s.dR(),this.$ti.i("hh<1>"))}}
A.hh.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s=this,r=s.b,q=s.c,p=s.a
if(r!==p.e)throw A.b(A.a4(p))
else if(q>=r.length){s.d=null
return!1}else{s.d=r[q]
s.c=q+1
return!0}}}
A.cn.prototype={
gu(a){var s=this,r=new A.cX(s,s.r,A.i(s).i("cX<1>"))
r.c=s.e
return r},
gk(a){return this.a},
gC(a){return this.a===0},
gK(a){return this.a!==0},
E(a,b){var s,r
if(typeof b=="string"&&b!=="__proto__"){s=this.b
if(s==null)return!1
return s[b]!=null}else{r=this.hF(b)
return r}},
hF(a){var s=this.d
if(s==null)return!1
return this.av(s[this.cv(a)],a)>=0},
gY(a){var s=this.e
if(s==null)throw A.b(A.b7("No elements"))
return s.a},
A(a,b){var s,r,q=this
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.dO(s==null?q.b=A.qK():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.dO(r==null?q.c=A.qK():r,b)}else return q.bG(b)},
bG(a){var s,r,q=this,p=q.d
if(p==null)p=q.d=A.qK()
s=q.cv(a)
r=p[s]
if(r==null)p[s]=[q.ct(a)]
else{if(q.av(r,a)>=0)return!1
r.push(q.ct(a))}return!0},
t(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.bd(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.bd(s.c,b)
else return s.cQ(b)},
cQ(a){var s,r,q,p,o=this,n=o.d
if(n==null)return!1
s=o.cv(a)
r=n[s]
q=o.av(r,a)
if(q<0)return!1
p=r.splice(q,1)[0]
if(0===r.length)delete n[s]
o.dQ(p)
return!0},
q(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.cs()}},
dO(a,b){if(a[b]!=null)return!1
a[b]=this.ct(b)
return!0},
bd(a,b){var s
if(a==null)return!1
s=a[b]
if(s==null)return!1
this.dQ(s)
delete a[b]
return!0},
cs(){this.r=this.r+1&1073741823},
ct(a){var s,r=this,q=new A.on(a)
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.c=s
r.f=s.b=q}++r.a
r.cs()
return q},
dQ(a){var s=this,r=a.c,q=a.b
if(r==null)s.e=q
else r.b=q
if(q==null)s.f=r
else q.c=r;--s.a
s.cs()},
cv(a){return J.aC(a)&1073741823},
av(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.B(a[r].a,b))return r
return-1}}
A.on.prototype={}
A.cX.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.b(A.a4(q))
else if(r==null){s.d=null
return!1}else{s.d=r.a
s.c=r.b
return!0}}}
A.mj.prototype={
$2(a,b){this.a.j(0,this.b.a(a),this.c.a(b))},
$S:70}
A.E.prototype={
gu(a){return new A.b6(a,this.gk(a),A.b_(a).i("b6<E.E>"))},
N(a,b){return this.h(a,b)},
gC(a){return this.gk(a)===0},
gK(a){return!this.gC(a)},
gY(a){if(this.gk(a)===0)throw A.b(A.b5())
return this.h(a,0)},
bx(a,b){return new A.aY(a,b.i("aY<0>"))},
ac(a,b,c){return new A.a1(a,b,A.b_(a).i("@<E.E>").J(c).i("a1<1,2>"))},
aa(a,b){return A.dW(a,b,null,A.b_(a).i("E.E"))},
fB(a,b){return A.dW(a,0,A.eI(b,"count",t.S),A.b_(a).i("E.E"))},
aJ(a,b){var s,r,q,p,o=this
if(o.gC(a)){s=J.rV(0,A.b_(a).i("E.E"))
return s}r=o.h(a,0)
q=A.bG(o.gk(a),r,!0,A.b_(a).i("E.E"))
for(p=1;p<o.gk(a);++p)q[p]=o.h(a,p)
return q},
dn(a){return this.aJ(a,!0)},
A(a,b){var s=this.gk(a)
this.sk(a,s+1)
this.j(a,s,b)},
P(a,b){var s,r=this.gk(a)
for(s=J.T(b);s.m();){this.A(a,s.gn());++r}},
hy(a,b,c){var s,r=this,q=r.gk(a),p=c-b
for(s=c;s<q;++s)r.j(a,s-p,r.h(a,s))
r.sk(a,q-p)},
q(a){this.sk(a,0)},
b8(a,b,c){A.bo(b,c,this.gk(a))
if(c>b)this.hy(a,b,c)},
k7(a,b,c,d){var s
A.bo(b,c,this.gk(a))
for(s=b;s<c;++s)this.j(a,s,d)},
aU(a,b,c,d,e){var s,r,q,p,o
A.bo(b,c,this.gk(a))
s=c-b
if(s===0)return
A.aN(e,"skipCount")
if(t.j.b(d)){r=e
q=d}else{q=J.hQ(d,e).aJ(0,!1)
r=0}p=J.ap(q)
if(r+s>p.gk(q))throw A.b(A.rT())
if(r<b)for(o=s-1;o>=0;--o)this.j(a,b+o,p.h(q,r+o))
else for(o=0;o<s;++o)this.j(a,b+o,p.h(q,r+o))},
l(a){return A.fo(a,"[","]")},
$im:1,
$id:1,
$iv:1}
A.G.prototype={
v(a,b,c){var s=A.i(this)
return A.t3(this,s.i("G.K"),s.i("G.V"),b,c)},
H(a,b){var s,r,q,p
for(s=this.gO(),s=s.gu(s),r=A.i(this).i("G.V");s.m();){q=s.gn()
p=this.h(0,q)
b.$2(q,p==null?r.a(p):p)}},
P(a,b){b.H(0,new A.mm(this))},
ga9(){return this.gO().ac(0,new A.mn(this),A.i(this).i("U<G.K,G.V>"))},
jn(a){var s,r,q
for(s=A.i(a),r=new A.bH(J.T(a.a),a.b,s.i("bH<1,2>")),s=s.y[1];r.m();){q=r.a
if(q==null)q=s.a(q)
this.j(0,q.a,q.b)}},
dl(a,b){var s,r,q,p,o=this,n=A.i(o),m=A.e([],n.i("u<G.K>"))
for(s=o.gO(),s=s.gu(s),n=n.i("G.V");s.m();){r=s.gn()
q=o.h(0,r)
if(b.$2(r,q==null?n.a(q):q))m.push(r)}for(n=m.length,p=0;p<m.length;m.length===n||(0,A.D)(m),++p)o.t(0,m[p])},
gk(a){var s=this.gO()
return s.gk(s)},
gC(a){var s=this.gO()
return s.gC(s)},
gK(a){var s=this.gO()
return s.gK(s)},
gag(){return new A.ef(this,A.i(this).i("ef<G.K,G.V>"))},
l(a){return A.qs(this)},
$ix:1}
A.mm.prototype={
$2(a,b){this.a.j(0,a,b)},
$S(){return A.i(this.a).i("~(G.K,G.V)")}}
A.mn.prototype={
$1(a){var s=this.a,r=s.h(0,a)
if(r==null)r=A.i(s).i("G.V").a(r)
return new A.U(a,r,A.i(s).i("U<G.K,G.V>"))},
$S(){return A.i(this.a).i("U<G.K,G.V>(G.K)")}}
A.mo.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.a(a)
r.a=(r.a+=s)+": "
s=A.a(b)
r.a+=s},
$S:42}
A.ef.prototype={
gk(a){var s=this.a
return s.gk(s)},
gC(a){var s=this.a
return s.gC(s)},
gK(a){var s=this.a
return s.gK(s)},
gY(a){var s=this.a,r=s.gO()
r=s.h(0,r.gY(r))
return r==null?this.$ti.y[1].a(r):r},
gu(a){var s=this.a,r=s.gO()
return new A.hm(r.gu(r),s,this.$ti.i("hm<1,2>"))}}
A.hm.prototype={
m(){var s=this,r=s.a
if(r.m()){s.c=s.b.h(0,r.gn())
return!0}s.c=null
return!1},
gn(){var s=this.c
return s==null?this.$ti.y[1].a(s):s}}
A.hy.prototype={
j(a,b,c){throw A.b(A.V("Cannot modify unmodifiable map"))},
P(a,b){throw A.b(A.V("Cannot modify unmodifiable map"))},
q(a){throw A.b(A.V("Cannot modify unmodifiable map"))},
t(a,b){throw A.b(A.V("Cannot modify unmodifiable map"))}}
A.dE.prototype={
v(a,b,c){return this.a.v(0,b,c)},
h(a,b){return this.a.h(0,b)},
j(a,b,c){this.a.j(0,b,c)},
H(a,b){this.a.H(0,b)},
gC(a){var s=this.a
return s.gC(s)},
gK(a){var s=this.a
return s.gK(s)},
gk(a){var s=this.a
return s.gk(s)},
gO(){return this.a.gO()},
t(a,b){return this.a.t(0,b)},
l(a){return this.a.l(0)},
gag(){return this.a.gag()},
ga9(){return this.a.ga9()},
$ix:1}
A.bM.prototype={
v(a,b,c){return new A.bM(this.a.v(0,b,c),b.i("@<0>").J(c).i("bM<1,2>"))}}
A.dA.prototype={
gu(a){var s=this
return new A.hl(s,s.c,s.d,s.b,s.$ti.i("hl<1>"))},
gC(a){return this.b===this.c},
gk(a){return(this.c-this.b&this.a.length-1)>>>0},
gY(a){var s=this,r=s.b
if(r===s.c)throw A.b(A.b5())
r=s.a[r]
return r==null?s.$ti.c.a(r):r},
N(a,b){var s=this,r=s.gk(0)
if(0>b||b>=r)A.av(A.fn(b,r,s,null,"index"))
r=s.a
r=r[(s.b+b&r.length-1)>>>0]
return r==null?s.$ti.c.a(r):r},
l(a){return A.fo(this,"{","}")},
fs(){var s,r,q=this,p=q.b
if(p===q.c)throw A.b(A.b5());++q.d
s=q.a
r=s[p]
if(r==null)r=q.$ti.c.a(r)
s[p]=null
q.b=(p+1&s.length-1)>>>0
return r},
bG(a){var s,r,q=this,p=q.a,o=q.c
p[o]=a
p=p.length
o=(o+1&p-1)>>>0
q.c=o
if(q.b===o){s=A.bG(p*2,null,!1,q.$ti.i("1?"))
p=q.a
o=q.b
r=p.length-o
B.b.aU(s,0,r,p,o)
B.b.aU(s,r,r+q.b,q.a,0)
q.b=0
q.c=q.a.length
q.a=s}++q.d}}
A.hl.prototype={
gn(){var s=this.e
return s==null?this.$ti.c.a(s):s},
m(){var s,r=this,q=r.a
if(r.c!==q.d)A.av(A.a4(q))
s=r.d
if(s===r.b){r.e=null
return!1}q=q.a
r.e=q[s]
r.d=(s+1&q.length-1)>>>0
return!0}}
A.bp.prototype={
gC(a){return this.gk(this)===0},
gK(a){return this.gk(this)!==0},
ac(a,b,c){return new A.c2(this,b,A.i(this).i("@<1>").J(c).i("c2<1,2>"))},
l(a){return A.fo(this,"{","}")},
aa(a,b){return A.tj(this,b,A.i(this).c)},
gY(a){var s=this.gu(this)
if(!s.m())throw A.b(A.b5())
return s.gn()},
N(a,b){var s,r
A.aN(b,"index")
s=this.gu(this)
for(r=b;s.m();){if(r===0)return s.gn();--r}throw A.b(A.fn(b,b-r,this,null,"index"))},
$im:1,
$id:1}
A.eo.prototype={}
A.ez.prototype={}
A.hj.prototype={
h(a,b){var s,r=this.b
if(r==null)return this.c.h(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.iP(b):s}},
gk(a){return this.b==null?this.c.a:this.aL().length},
gC(a){return this.gk(0)===0},
gK(a){return this.gk(0)>0},
gO(){if(this.b==null){var s=this.c
return new A.ah(s,A.i(s).i("ah<1>"))}return new A.hk(this)},
gag(){var s,r=this
if(r.b==null){s=r.c
return new A.aU(s,A.i(s).i("aU<2>"))}return A.ad(r.aL(),new A.oj(r),t.N,t.z)},
j(a,b,c){var s,r,q=this
if(q.b==null)q.c.j(0,b,c)
else if(q.I(b)){s=q.b
s[b]=c
r=q.a
if(r==null?s!=null:r!==s)r[b]=null}else q.eH().j(0,b,c)},
P(a,b){b.H(0,new A.oi(this))},
I(a){if(this.b==null)return this.c.I(a)
if(typeof a!="string")return!1
return Object.prototype.hasOwnProperty.call(this.a,a)},
t(a,b){if(this.b!=null&&!this.I(b))return null
return this.eH().t(0,b)},
q(a){var s,r=this
if(r.b==null)r.c.q(0)
else{if(r.c!=null)B.b.q(r.aL())
r.a=r.b=null
s=t.z
r.c=A.y(s,s)}},
H(a,b){var s,r,q,p,o=this
if(o.b==null)return o.c.H(0,b)
s=o.aL()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.p6(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.b(A.a4(o))}},
aL(){var s=this.c
if(s==null)s=this.c=A.e(Object.keys(this.a),t.s)
return s},
eH(){var s,r,q,p,o,n=this
if(n.b==null)return n.c
s=A.y(t.N,t.z)
r=n.aL()
for(q=0;p=r.length,q<p;++q){o=r[q]
s.j(0,o,n.h(0,o))}if(p===0)r.push("")
else B.b.q(r)
n.a=n.b=null
return n.c=s},
iP(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.p6(this.a[a])
return this.b[a]=s}}
A.oj.prototype={
$1(a){return this.a.h(0,a)},
$S:34}
A.oi.prototype={
$2(a,b){this.a.j(0,a,b)},
$S:23}
A.hk.prototype={
gk(a){return this.a.gk(0)},
N(a,b){var s=this.a
return s.b==null?s.gO().N(0,b):s.aL()[b]},
gu(a){var s=this.a
if(s.b==null){s=s.gO()
s=s.gu(s)}else{s=s.aL()
s=new J.cx(s,s.length,A.ai(s).i("cx<1>"))}return s}}
A.ee.prototype={
B(){var s,r,q=this
q.h8()
s=q.a
r=s.a
s.a=""
s=q.c
s.A(0,A.u9(r.charCodeAt(0)==0?r:r,q.b))
s.B()}}
A.oS.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:true})
return s}catch(r){}return null},
$S:36}
A.oR.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:false})
return s}catch(r){}return null},
$S:36}
A.ig.prototype={
ks(a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a="Invalid base64 encoding length "
a2=A.bo(a1,a2,a0.length)
s=$.uZ()
for(r=a1,q=r,p=null,o=-1,n=-1,m=0;r<a2;r=l){l=r+1
k=a0.charCodeAt(r)
if(k===37){j=l+2
if(j<=a2){i=A.pQ(a0.charCodeAt(l))
h=A.pQ(a0.charCodeAt(l+1))
g=i*16+h-(h&256)
if(g===37)g=-1
l=j}else g=-1}else g=k
if(0<=g&&g<=127){f=s[g]
if(f>=0){g=u.U.charCodeAt(f)
if(g===k)continue
k=g}else{if(f===-1){if(o<0){e=p==null?null:p.a.length
if(e==null)e=0
o=e+(r-q)
n=r}++m
if(k===61)continue}k=g}if(f!==-2){if(p==null){p=new A.a6("")
e=p}else e=p
e.a+=B.a.p(a0,q,r)
d=A.as(k)
e.a+=d
q=l
continue}}throw A.b(A.aa("Invalid base64 data",a0,r))}if(p!=null){e=B.a.p(a0,q,a2)
e=p.a+=e
d=e.length
if(o>=0)A.rB(a0,n,a2,o,m,d)
else{c=B.d.ah(d-1,4)+1
if(c===1)throw A.b(A.aa(a,a0,a2))
while(c<4){e+="="
p.a=e;++c}}e=p.a
return B.a.b9(a0,a1,a2,e.charCodeAt(0)==0?e:e)}b=a2-a1
if(o>=0)A.rB(a0,n,a2,o,m,b)
else{c=B.d.ah(b,4)
if(c===1)throw A.b(A.aa(a,a0,a2))
if(c>1)a0=B.a.b9(a0,a2,a2,c===2?"==":"=")}return a0}}
A.ih.prototype={
ap(a){return new A.oQ(new A.hB(new A.eD(!1),a,a.a),new A.nO(u.U))}}
A.nO.prototype={
jK(a){return new Uint8Array(a)},
jZ(a,b,c,d){var s,r=this,q=(r.a&3)+(c-b),p=B.d.aC(q,3),o=p*4
if(d&&q-p*3>0)o+=4
s=r.jK(o)
r.a=A.wV(r.b,a,b,c,d,s,0,r.a)
if(o>0)return s
return null}}
A.nP.prototype={
A(a,b){this.dT(b,0,b.length,!1)},
B(){this.dT(B.bt,0,0,!0)}}
A.oQ.prototype={
dT(a,b,c,d){var s=this.b.jZ(a,b,c,d)
if(s!=null)this.a.b1(s,0,s.length,d)}}
A.ij.prototype={}
A.nW.prototype={
A(a,b){this.a.a.a+=b},
B(){this.a.B()}}
A.eU.prototype={}
A.hs.prototype={
A(a,b){this.b.push(b)},
B(){this.a.$1(this.b)}}
A.eX.prototype={}
A.df.prototype={
kc(a){return new A.hg(this,a)},
ap(a){throw A.b(A.V("This converter does not support chunked conversions: "+this.l(0)))}}
A.hg.prototype={
ap(a){return this.a.ap(new A.ee(this.b.a,a,new A.a6("")))}}
A.jb.prototype={}
A.dv.prototype={
l(a){var s=A.fc(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+s}}
A.fs.prototype={
l(a){return"Cyclic error in JSON stringify"}}
A.lZ.prototype={
U(a,b){var s=A.u9(a,this.gjP().a)
return s},
aP(a){return this.U(a,null)},
a3(a,b){var s=A.x0(a,this.gk0().b,null)
return s},
jY(a){return this.a3(a,null)},
gk0(){return B.aR},
gjP(){return B.a3}}
A.m0.prototype={
ap(a){return new A.oh(null,this.b,a)}}
A.oh.prototype={
A(a,b){var s,r=this
if(r.d)throw A.b(A.b7("Only one call to add allowed"))
r.d=!0
s=r.c.eQ()
A.ty(b,s,r.b,r.a)
s.B()},
B(){}}
A.m_.prototype={
ap(a){return new A.ee(this.a,a,new A.a6(""))}}
A.ol.prototype={
fH(a){var s,r,q,p,o,n=this,m=a.length
for(s=0,r=0;r<m;++r){q=a.charCodeAt(r)
if(q>92){if(q>=55296){p=q&64512
if(p===55296){o=r+1
o=!(o<m&&(a.charCodeAt(o)&64512)===56320)}else o=!1
if(!o)if(p===56320){p=r-1
p=!(p>=0&&(a.charCodeAt(p)&64512)===55296)}else p=!1
else p=!0
if(p){if(r>s)n.ci(a,s,r)
s=r+1
n.L(92)
n.L(117)
n.L(100)
p=q>>>8&15
n.L(p<10?48+p:87+p)
p=q>>>4&15
n.L(p<10?48+p:87+p)
p=q&15
n.L(p<10?48+p:87+p)}}continue}if(q<32){if(r>s)n.ci(a,s,r)
s=r+1
n.L(92)
switch(q){case 8:n.L(98)
break
case 9:n.L(116)
break
case 10:n.L(110)
break
case 12:n.L(102)
break
case 13:n.L(114)
break
default:n.L(117)
n.L(48)
n.L(48)
p=q>>>4&15
n.L(p<10?48+p:87+p)
p=q&15
n.L(p<10?48+p:87+p)
break}}else if(q===34||q===92){if(r>s)n.ci(a,s,r)
s=r+1
n.L(92)
n.L(q)}}if(s===0)n.a2(a)
else if(s<m)n.ci(a,s,m)},
cr(a){var s,r,q,p
for(s=this.a,r=s.length,q=0;q<r;++q){p=s[q]
if(a==null?p==null:a===p)throw A.b(new A.fs(a,null))}s.push(a)},
cg(a){var s,r,q,p,o=this
if(o.fG(a))return
o.cr(a)
try{s=o.b.$1(a)
if(!o.fG(s)){q=A.t_(a,null,o.geh())
throw A.b(q)}o.a.pop()}catch(p){r=A.N(p)
q=A.t_(a,r,o.geh())
throw A.b(q)}},
fG(a){var s,r=this
if(typeof a=="number"){if(!isFinite(a))return!1
r.kY(a)
return!0}else if(a===!0){r.a2("true")
return!0}else if(a===!1){r.a2("false")
return!0}else if(a==null){r.a2("null")
return!0}else if(typeof a=="string"){r.a2('"')
r.fH(a)
r.a2('"')
return!0}else if(t.j.b(a)){r.cr(a)
r.kW(a)
r.a.pop()
return!0}else if(t.f.b(a)){r.cr(a)
s=r.kX(a)
r.a.pop()
return s}else return!1},
kW(a){var s,r,q=this
q.a2("[")
s=J.ap(a)
if(s.gK(a)){q.cg(s.h(a,0))
for(r=1;r<s.gk(a);++r){q.a2(",")
q.cg(s.h(a,r))}}q.a2("]")},
kX(a){var s,r,q,p,o=this,n={}
if(a.gC(a)){o.a2("{}")
return!0}s=a.gk(a)*2
r=A.bG(s,null,!1,t.X)
q=n.a=0
n.b=!0
a.H(0,new A.om(n,r))
if(!n.b)return!1
o.a2("{")
for(p='"';q<s;q+=2,p=',"'){o.a2(p)
o.fH(A.aP(r[q]))
o.a2('":')
o.cg(r[q+1])}o.a2("}")
return!0}}
A.om.prototype={
$2(a,b){var s,r,q,p
if(typeof a!="string")this.a.b=!1
s=this.b
r=this.a
q=r.a
p=r.a=q+1
s[q]=a
r.a=p+1
s[p]=b},
$S:42}
A.ok.prototype={
geh(){var s=this.c
return s instanceof A.a6?s.l(0):null},
kY(a){this.c.by(B.c.l(a))},
a2(a){this.c.by(a)},
ci(a,b,c){this.c.by(B.a.p(a,b,c))},
L(a){this.c.L(a)}}
A.fU.prototype={
A(a,b){this.b1(b,0,b.length,!1)},
eQ(){return new A.oF(new A.a6(""),this)}}
A.nX.prototype={
B(){this.a.$0()},
L(a){var s=this.b,r=A.as(a)
s.a+=r},
by(a){this.b.a+=a}}
A.oF.prototype={
B(){if(this.a.a.length!==0)this.cw()
this.b.B()},
L(a){var s=this.a,r=A.as(a)
if((s.a+=r).length>16)this.cw()},
by(a){if(this.a.a.length!==0)this.cw()
this.b.A(0,a)},
cw(){var s=this.a,r=s.a
s.a=""
this.b.A(0,r.charCodeAt(0)==0?r:r)}}
A.er.prototype={
B(){},
b1(a,b,c,d){var s,r,q
if(b!==0||c!==a.length)for(s=this.a,r=b;r<c;++r){q=A.as(a.charCodeAt(r))
s.a+=q}else this.a.a+=a
if(d)this.B()},
A(a,b){this.a.a+=b},
jv(a){return new A.hB(new A.eD(a),this,this.a)},
eQ(){return new A.nX(this.gjz(),this.a)}}
A.hB.prototype={
B(){this.a.ka(this.c)
this.b.B()},
A(a,b){this.b1(b,0,b.length,!1)},
b1(a,b,c,d){var s=this.c,r=this.a.dU(a,b,c,!1)
s.a+=r
if(d)this.B()}}
A.nB.prototype={
aP(a){return B.P.b3(a)}}
A.nD.prototype={
b3(a){var s,r,q=A.bo(0,null,a.length)
if(q===0)return new Uint8Array(0)
s=new Uint8Array(q*3)
r=new A.hA(s)
if(r.e_(a,0,q)!==q)r.bR()
return B.m.bb(s,0,r.b)},
ap(a){return new A.oT(new A.nW(a),new Uint8Array(1024))}}
A.hA.prototype={
bR(){var s=this,r=s.c,q=s.b,p=s.b=q+1
r.$flags&2&&A.Z(r)
r[q]=239
q=s.b=p+1
r[p]=191
s.b=q+1
r[q]=189},
eK(a,b){var s,r,q,p,o=this
if((b&64512)===56320){s=65536+((a&1023)<<10)|b&1023
r=o.c
q=o.b
p=o.b=q+1
r.$flags&2&&A.Z(r)
r[q]=s>>>18|240
q=o.b=p+1
r[p]=s>>>12&63|128
p=o.b=q+1
r[q]=s>>>6&63|128
o.b=p+1
r[p]=s&63|128
return!0}else{o.bR()
return!1}},
e_(a,b,c){var s,r,q,p,o,n,m,l,k=this
if(b!==c&&(a.charCodeAt(c-1)&64512)===55296)--c
for(s=k.c,r=s.$flags|0,q=s.length,p=b;p<c;++p){o=a.charCodeAt(p)
if(o<=127){n=k.b
if(n>=q)break
k.b=n+1
r&2&&A.Z(s)
s[n]=o}else{n=o&64512
if(n===55296){if(k.b+4>q)break
m=p+1
if(k.eK(o,a.charCodeAt(m)))p=m}else if(n===56320){if(k.b+3>q)break
k.bR()}else if(o<=2047){n=k.b
l=n+1
if(l>=q)break
k.b=l
r&2&&A.Z(s)
s[n]=o>>>6|192
k.b=l+1
s[l]=o&63|128}else{n=k.b
if(n+2>=q)break
l=k.b=n+1
r&2&&A.Z(s)
s[n]=o>>>12|224
n=k.b=l+1
s[l]=o>>>6&63|128
k.b=n+1
s[n]=o&63|128}}}return p}}
A.oT.prototype={
B(){if(this.a!==0){this.b1("",0,0,!0)
return}this.d.a.B()},
b1(a,b,c,d){var s,r,q,p,o,n=this
n.b=0
s=b===c
if(s&&!d)return
r=n.a
if(r!==0){if(n.eK(r,!s?a.charCodeAt(b):0))++b
n.a=0}s=n.d
r=n.c
q=c-1
p=r.length-3
do{b=n.e_(a,b,c)
o=d&&b===c
if(b===q&&(a.charCodeAt(b)&64512)===55296){if(d&&n.b<p)n.bR()
else n.a=a.charCodeAt(b);++b}s.A(0,B.m.bb(r,0,n.b))
if(o)s.B()
n.b=0}while(b<c)
if(d)n.B()}}
A.nC.prototype={
b3(a){return new A.eD(this.a).dU(a,0,null,!0)},
ap(a){return a.jv(this.a)}}
A.eD.prototype={
dU(a,b,c,d){var s,r,q,p,o,n,m=this,l=A.bo(b,c,J.W(a))
if(b===l)return""
if(a instanceof Uint8Array){s=a
r=s
q=0}else{r=A.xz(a,b,l)
l-=b
q=b
b=0}if(d&&l-b>=15){p=m.a
o=A.xy(p,r,b,l)
if(o!=null){if(!p)return o
if(o.indexOf("\ufffd")<0)return o}}o=m.cB(r,b,l,d)
p=m.b
if((p&1)!==0){n=A.tT(p)
m.b=0
throw A.b(A.aa(n,a,q+m.c))}return o},
cB(a,b,c,d){var s,r,q=this
if(c-b>1000){s=B.d.aC(b+c,2)
r=q.cB(a,b,s,!1)
if((q.b&1)!==0)return r
return r+q.cB(a,s,c,d)}return q.jO(a,b,c,d)},
ka(a){var s,r=this.b
this.b=0
if(r<=32)return
if(this.a){s=A.as(65533)
a.a+=s}else throw A.b(A.aa(A.tT(77),null,null))},
jO(a,b,c,d){var s,r,q,p,o,n,m,l=this,k=65533,j=l.b,i=l.c,h=new A.a6(""),g=b+1,f=a[b]
A:for(s=l.a;;){for(;;g=p){r="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFGGGGGGGGGGGGGGGGHHHHHHHHHHHHHHHHHHHHHHHHHHHIHHHJEEBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKCCCCCCCCCCCCDCLONNNMEEEEEEEEEEE".charCodeAt(f)&31
i=j<=32?f&61694>>>r:(f&63|i<<6)>>>0
j=" \x000:XECCCCCN:lDb \x000:XECCCCCNvlDb \x000:XECCCCCN:lDb AAAAA\x00\x00\x00\x00\x00AAAAA00000AAAAA:::::AAAAAGG000AAAAA00KKKAAAAAG::::AAAAA:IIIIAAAAA000\x800AAAAA\x00\x00\x00\x00 AAAAA".charCodeAt(j+r)
if(j===0){q=A.as(i)
h.a+=q
if(g===c)break A
break}else if((j&1)!==0){if(s)switch(j){case 69:case 67:q=A.as(k)
h.a+=q
break
case 65:q=A.as(k)
h.a+=q;--g
break
default:q=A.as(k)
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
break}p=n}if(o-g<20)for(m=g;m<o;++m){q=A.as(a[m])
h.a+=q}else{q=A.tl(a,g,o)
h.a+=q}if(o===c)break A
g=p}else g=p}if(d&&j>32)if(s){s=A.as(k)
h.a+=s}else{l.b=77
l.c=c
return""}l.b=j
l.c=i
s=h.a
return s.charCodeAt(0)==0?s:s}}
A.hD.prototype={}
A.oO.prototype={
$2(a,b){var s,r
if(typeof b=="string")this.a.set(a,b)
else if(b==null)this.a.set(a,"")
else for(s=J.T(b),r=this.a;s.m();){b=s.gn()
if(typeof b=="string")r.append(a,b)
else if(b==null)r.append(a,"")
else A.bT(b)}},
$S:23}
A.aD.prototype={
d4(a){return A.ja(this.b-a.b,this.a-a.a)},
S(a,b){if(b==null)return!1
return b instanceof A.aD&&this.a===b.a&&this.b===b.b&&this.c===b.c},
gD(a){return A.bI(this.a,this.b,B.i,B.i)},
fc(a){var s=this.a,r=a.a
if(s>=r)s=s===r&&this.b<a.b
else s=!0
return s},
a7(a,b){var s=B.d.a7(this.a,b.a)
if(s!==0)return s
return B.d.a7(this.b,b.b)},
l(a){var s=this,r=A.rI(A.fM(s)),q=A.bi(A.tc(s)),p=A.bi(A.t8(s)),o=A.bi(A.t9(s)),n=A.bi(A.tb(s)),m=A.bi(A.td(s)),l=A.iH(A.ta(s)),k=s.b,j=k===0?"":A.iH(k)
k=r+"-"+q
if(s.c)return k+"-"+p+" "+o+":"+n+":"+m+"."+l+j+"Z"
else return k+"-"+p+" "+o+":"+n+":"+m+"."+l+j},
kR(){var s=this,r=A.fM(s)>=-9999&&A.fM(s)<=9999?A.rI(A.fM(s)):A.vJ(A.fM(s)),q=A.bi(A.tc(s)),p=A.bi(A.t8(s)),o=A.bi(A.t9(s)),n=A.bi(A.tb(s)),m=A.bi(A.td(s)),l=A.iH(A.ta(s)),k=s.b,j=k===0?"":A.iH(k)
k=r+"-"+q
if(s.c)return k+"-"+p+"T"+o+":"+n+":"+m+"."+l+j+"Z"
else return k+"-"+p+"T"+o+":"+n+":"+m+"."+l+j}}
A.aE.prototype={
S(a,b){if(b==null)return!1
return b instanceof A.aE&&this.a===b.a},
gD(a){return B.d.gD(this.a)},
a7(a,b){return B.d.a7(this.a,b.a)},
l(a){var s,r,q,p,o,n=this.a,m=B.d.aC(n,36e8),l=n%36e8
if(n<0){m=0-m
n=0-l
s="-"}else{n=l
s=""}r=B.d.aC(n,6e7)
n%=6e7
q=r<10?"0":""
p=B.d.aC(n,1e6)
o=p<10?"0":""
return s+m+":"+q+r+":"+o+p+"."+B.a.fi(B.d.l(n%1e6),6,"0")}}
A.o_.prototype={
l(a){return this.X()}}
A.K.prototype={
gba(){return A.wy(this)}}
A.eO.prototype={
l(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.fc(s)
return"Assertion failed"}}
A.bu.prototype={}
A.aT.prototype={
gcE(){return"Invalid argument"+(!this.a?"(s)":"")},
gcD(){return""},
l(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.a(p),n=s.gcE()+q+o
if(!s.a)return n
return n+s.gcD()+": "+A.fc(s.gde())},
gde(){return this.b}}
A.dQ.prototype={
gde(){return this.b},
gcE(){return"RangeError"},
gcD(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.a(q):""
else if(q==null)s=": Not greater than or equal to "+A.a(r)
else if(q>r)s=": Not in inclusive range "+A.a(r)+".."+A.a(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.a(r)
return s}}
A.fm.prototype={
gde(){return this.b},
gcE(){return"RangeError"},
gcD(){if(this.b<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gk(a){return this.f}}
A.dZ.prototype={
l(a){return"Unsupported operation: "+this.a}}
A.fW.prototype={
l(a){return"UnimplementedError: "+this.a}}
A.bs.prototype={
l(a){return"Bad state: "+this.a}}
A.f0.prototype={
l(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.fc(s)+"."}}
A.fJ.prototype={
l(a){return"Out of Memory"},
gba(){return null},
$iK:1}
A.dT.prototype={
l(a){return"Stack Overflow"},
gba(){return null},
$iK:1}
A.bO.prototype={
l(a){return"Exception: "+this.a}}
A.bj.prototype={
l(a){var s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=""!==h?"FormatException: "+h:"FormatException",f=this.c,e=this.b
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
k=""}return g+l+B.a.p(e,i,j)+k+"\n"+B.a.cl(" ",f-i+l.length)+"^\n"}else return f!=null?g+(" (at offset "+A.a(f)+")"):g}}
A.d.prototype={
ac(a,b,c){return A.ad(this,b,A.i(this).i("d.E"),c)},
bx(a,b){return new A.aY(this,b.i("aY<0>"))},
bS(a,b){var s
for(s=this.gu(this);s.m();)if(b.$1(s.gn()))return!0
return!1},
aJ(a,b){var s=A.i(this).i("d.E")
if(b)s=A.P(this,s)
else{s=A.P(this,s)
s.$flags=1
s=s}return s},
dn(a){return this.aJ(0,!0)},
gk(a){var s,r=this.gu(this)
for(s=0;r.m();)++s
return s},
gC(a){return!this.gu(this).m()},
gK(a){return!this.gC(this)},
aa(a,b){return A.tj(this,b,A.i(this).i("d.E"))},
gY(a){var s=this.gu(this)
if(!s.m())throw A.b(A.b5())
return s.gn()},
N(a,b){var s,r
A.aN(b,"index")
s=this.gu(this)
for(r=b;s.m();){if(r===0)return s.gn();--r}throw A.b(A.fn(b,b-r,this,null,"index"))},
l(a){return A.w3(this,"(",")")}}
A.U.prototype={
l(a){return"MapEntry("+A.a(this.a)+": "+A.a(this.b)+")"}}
A.I.prototype={
gD(a){return A.n.prototype.gD.call(this,0)},
l(a){return"null"}}
A.n.prototype={$in:1,
S(a,b){return this===b},
gD(a){return A.cP(this)},
l(a){return"Instance of '"+A.fN(this)+"'"},
gM(a){return A.pP(this)},
toString(){return this.l(this)}}
A.hw.prototype={
l(a){return""},
$iaW:1}
A.a6.prototype={
gk(a){return this.a.length},
by(a){var s=A.a(a)
this.a+=s},
L(a){var s=A.as(a)
this.a+=s},
l(a){var s=this.a
return s.charCodeAt(0)==0?s:s}}
A.nA.prototype={
$2(a,b){var s,r,q,p=B.a.bq(b,"=")
if(p===-1){if(b!=="")a.j(0,A.oP(b,0,b.length,this.a,!0),"")}else if(p!==0){s=B.a.p(b,0,p)
r=B.a.ai(b,p+1)
q=this.a
a.j(0,A.oP(s,0,s.length,q,!0),A.oP(r,0,r.length,q,!0))}return a},
$S:74}
A.nz.prototype={
$2(a,b){throw A.b(A.aa("Illegal IPv6 address, "+a,this.a,b))},
$S:75}
A.eA.prototype={
gcS(){var s,r,q,p,o=this,n=o.w
if(n===$){s=o.a
r=s.length!==0?s+":":""
q=o.c
p=q==null
if(!p||s==="file"){s=r+"//"
r=o.b
if(r.length!==0)s=s+r+"@"
if(!p)s+=q
r=o.d
if(r!=null)s=s+":"+A.a(r)}else s=r
s+=o.e
r=o.f
if(r!=null)s=s+"?"+r
r=o.r
if(r!=null)s=s+"#"+r
n=o.w=s.charCodeAt(0)==0?s:s}return n},
gfk(){var s,r,q=this,p=q.x
if(p===$){s=q.e
if(s.length!==0&&s.charCodeAt(0)===47)s=B.a.ai(s,1)
r=s.length===0?B.a4:A.qr(new A.a1(A.e(s.split("/"),t.s),A.yM(),t.cs),t.N)
q.x!==$&&A.a3()
p=q.x=r}return p},
gD(a){var s,r=this,q=r.y
if(q===$){s=B.a.gD(r.gcS())
r.y!==$&&A.a3()
r.y=s
q=s}return q},
gdh(){var s,r=this,q=r.z
if(q===$){s=r.f
s=A.tw(s==null?"":s)
r.z!==$&&A.a3()
q=r.z=new A.bM(s,t.dw)}return q},
gfE(){return this.b},
gd9(){var s=this.c
if(s==null)return""
if(B.a.F(s,"[")&&!B.a.W(s,"v",1))return B.a.p(s,1,s.length-1)
return s},
gc6(){var s=this.d
return s==null?A.tM(this.a):s},
gdg(){var s=this.f
return s==null?"":s},
gf4(){var s=this.r
return s==null?"":s},
ft(a){var s,r,q,p,o=this,n=o.a,m=n==="file",l=o.b,k=o.d,j=o.c
if(!(j!=null))j=l.length!==0||k!=null||m?"":null
s=o.e
if(!m)r=j!=null&&s.length!==0
else r=!0
if(r&&!B.a.F(s,"/"))s="/"+s
q=s
p=A.qQ(null,0,0,a)
return A.qO(n,l,j,k,q,p,o.r)},
gfb(){return this.a.length!==0},
gf7(){return this.c!=null},
gfa(){return this.f!=null},
gf8(){return this.r!=null},
l(a){return this.gcS()},
S(a,b){var s,r,q,p=this
if(b==null)return!1
if(p===b)return!0
s=!1
if(t.dD.b(b))if(p.a===b.gcm())if(p.c!=null===b.gf7())if(p.b===b.gfE())if(p.gd9()===b.gd9())if(p.gc6()===b.gc6())if(p.e===b.gfj()){r=p.f
q=r==null
if(!q===b.gfa()){if(q)r=""
if(r===b.gdg()){r=p.r
q=r==null
if(!q===b.gf8()){s=q?"":r
s=s===b.gf4()}}}}return s},
$ifZ:1,
gcm(){return this.a},
gfj(){return this.e}}
A.oN.prototype={
$2(a,b){var s=this.b,r=this.a
s.a+=r.a
r.a="&"
r=A.eC(1,a,B.k,!0)
r=s.a+=r
if(b!=null&&b.length!==0){s.a=r+"="
r=A.eC(1,b,B.k,!0)
s.a+=r}},
$S:95}
A.oM.prototype={
$2(a,b){var s,r
if(b==null||typeof b=="string")this.a.$2(a,b)
else for(s=J.T(b),r=this.a;s.m();)r.$2(a,s.gn())},
$S:23}
A.ny.prototype={
gfD(){var s,r,q,p,o=this,n=null,m=o.c
if(m==null){m=o.a
s=o.b[0]+1
r=B.a.c0(m,"?",s)
q=m.length
if(r>=0){p=A.eB(m,r+1,q,256,!1,!1)
q=r}else p=n
m=o.c=new A.ha("data","",n,n,A.eB(m,s,q,128,!1,!1),p,n)}return m},
l(a){var s=this.a
return this.b[0]===-1?"data:"+s:s}}
A.ht.prototype={
gfb(){return this.b>0},
gf7(){return this.c>0},
gf9(){return this.c>0&&this.d+1<this.e},
gfa(){return this.f<this.r},
gf8(){return this.r<this.a.length},
gcm(){var s=this.w
return s==null?this.w=this.hE():s},
hE(){var s,r=this,q=r.b
if(q<=0)return""
s=q===4
if(s&&B.a.F(r.a,"http"))return"http"
if(q===5&&B.a.F(r.a,"https"))return"https"
if(s&&B.a.F(r.a,"file"))return"file"
if(q===7&&B.a.F(r.a,"package"))return"package"
return B.a.p(r.a,0,q)},
gfE(){var s=this.c,r=this.b+3
return s>r?B.a.p(this.a,r,s-1):""},
gd9(){var s=this.c
return s>0?B.a.p(this.a,s,this.d):""},
gc6(){var s,r=this
if(r.gf9())return A.r6(B.a.p(r.a,r.d+1,r.e))
s=r.b
if(s===4&&B.a.F(r.a,"http"))return 80
if(s===5&&B.a.F(r.a,"https"))return 443
return 0},
gfj(){return B.a.p(this.a,this.e,this.f)},
gdg(){var s=this.f,r=this.r
return s<r?B.a.p(this.a,s+1,r):""},
gf4(){var s=this.r,r=this.a
return s<r.length?B.a.ai(r,s+1):""},
gfk(){var s,r,q=this.e,p=this.f,o=this.a
if(B.a.W(o,"/",q))++q
if(q===p)return B.a4
s=A.e([],t.s)
for(r=q;r<p;++r)if(o.charCodeAt(r)===47){s.push(B.a.p(o,q,r))
q=r+1}s.push(B.a.p(o,q,p))
return A.qr(s,t.N)},
gdh(){if(this.f>=this.r)return B.bE
return new A.bM(A.tw(this.gdg()),t.dw)},
ft(a){var s,r,q,p,o,n=this,m=null,l=n.gcm(),k=l==="file",j=n.c,i=j>0?B.a.p(n.a,n.b+3,j):"",h=n.gf9()?n.gc6():m
j=n.c
if(j>0)s=B.a.p(n.a,j,n.d)
else s=i.length!==0||h!=null||k?"":m
j=n.a
r=B.a.p(j,n.e,n.f)
if(!k)q=s!=null&&r.length!==0
else q=!0
if(q&&!B.a.F(r,"/"))r="/"+r
p=A.qQ(m,0,0,a)
q=n.r
o=q<j.length?B.a.ai(j,q+1):m
return A.qO(l,i,s,h,r,p,o)},
gD(a){var s=this.x
return s==null?this.x=B.a.gD(this.a):s},
S(a,b){if(b==null)return!1
if(this===b)return!0
return t.dD.b(b)&&this.a===b.l(0)},
l(a){return this.a},
$ifZ:1}
A.ha.prototype={}
A.bK.prototype={}
A.my.prototype={
l(a){return"Promise was rejected with a value of `"+(this.a?"undefined":"null")+"`."}}
A.pY.prototype={
$1(a){var s,r,q,p
if(A.u8(a))return a
s=this.a
if(s.I(a))return s.h(0,a)
if(t.f.b(a)){r={}
s.j(0,a,r)
for(s=a.gO(),s=s.gu(s);s.m();){q=s.gn()
r[q]=this.$1(a.h(0,q))}return r}else if(t.hf.b(a)){p=[]
s.j(0,a,p)
B.b.P(p,J.qb(a,this,t.z))
return p}else return a},
$S:77}
A.q5.prototype={
$1(a){return this.a.aD(a)},
$S:21}
A.q6.prototype={
$1(a){if(a==null)return this.a.aE(new A.my(a===undefined))
return this.a.aE(a)},
$S:21}
A.f9.prototype={}
A.hu.prototype={}
A.ci.prototype={
gk(a){return this.a.gk(0)},
kC(a){var s,r=this.c
if(r<=0)return!0
s=this.dY(r-1)
this.a.bG(a)
return s},
dY(a){var s,r,q
for(s=this.a,r=!1;(s.c-s.b&s.a.length-1)>>>0>a;r=!0){q=s.fs()
A.eJ(q.b,q.c,null)}return r}}
A.it.prototype={
kD(a,b,c){this.a.aI(a,new A.iu()).kC(new A.hu(b,c,$.A))},
ke(a){var s,r,q,p,o,n,m,l="Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (arguments must be a two-element list, channel name and new capacity)",k="Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (arguments must be a two-element list, channel name and flag state)",j=J.vp(B.aa.gaO(a),a.byteOffset,a.byteLength)
if(j[0]===7){s=j[1]
if(s>=254)throw A.b(A.ag("Unrecognized message sent to dev.flutter/channel-buffers (method name too long)"))
r=2+s
q=B.k.aP(B.m.bb(j,2,r))
switch(q){case"resize":if(j[r]!==12)throw A.b(A.ag(l))
p=r+1
if(j[p]<2)throw A.b(A.ag(l));++p
if(j[p]!==7)throw A.b(A.ag("Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (first argument must be a string)"));++p
o=j[p]
if(o>=254)throw A.b(A.ag("Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (channel name must be less than 254 characters long)"));++p
r=p+o
n=B.k.aP(B.m.bb(j,p,r))
if(j[r]!==3)throw A.b(A.ag("Invalid arguments for 'resize' method sent to dev.flutter/channel-buffers (second argument must be an integer in the range 0 to 2147483647)"))
this.fv(n,a.getUint32(r+1,B.T===$.uH()))
break
case"overflow":if(j[r]!==12)throw A.b(A.ag(k))
p=r+1
if(j[p]<2)throw A.b(A.ag(k));++p
if(j[p]!==7)throw A.b(A.ag("Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (first argument must be a string)"));++p
o=j[p]
if(o>=254)throw A.b(A.ag("Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (channel name must be less than 254 characters long)"));++p
r=p+o
B.k.aP(B.m.bb(j,p,r))
r=j[r]
if(r!==1&&r!==2)throw A.b(A.ag("Invalid arguments for 'overflow' method sent to dev.flutter/channel-buffers (second argument must be a boolean)"))
break
default:throw A.b(A.ag("Unrecognized method '"+q+"' sent to dev.flutter/channel-buffers"))}}else{m=A.e(B.k.aP(j).split("\r"),t.s)
if(m.length===3&&m[0]==="resize")this.fv(m[1],A.r6(m[2]))
else throw A.b(A.ag("Unrecognized message "+A.a(m)+" sent to dev.flutter/channel-buffers."))}},
fv(a,b){var s=this.a,r=s.h(0,a)
if(r==null)s.j(0,a,new A.ci(A.dB(b,t.ah),b))
else{r.c=b
r.dY(b)}}}
A.iu.prototype={
$0(){return new A.ci(A.dB(1,t.ah),1)},
$S:78}
A.fE.prototype={
S(a,b){if(b==null)return!1
return b instanceof A.fE&&b.a===this.a&&b.b===this.b},
gD(a){return A.bI(this.a,this.b,B.i,B.i)},
l(a){return"OffsetBase("+B.c.aS(this.a,1)+", "+B.c.aS(this.b,1)+")"}}
A.cL.prototype={
S(a,b){if(b==null)return!1
return b instanceof A.cL&&b.a===this.a&&b.b===this.b},
gD(a){return A.bI(this.a,this.b,B.i,B.i)},
l(a){return"Offset("+B.c.aS(this.a,1)+", "+B.c.aS(this.b,1)+")"}}
A.bq.prototype={
S(a,b){if(b==null)return!1
return b instanceof A.bq&&b.a===this.a&&b.b===this.b},
gD(a){return A.bI(this.a,this.b,B.i,B.i)},
l(a){return"Size("+B.c.aS(this.a,1)+", "+B.c.aS(this.b,1)+")"}}
A.dw.prototype={
X(){return"KeyEventType."+this.b},
gkn(){switch(this.a){case 0:var s="Key Down"
break
case 1:s="Key Up"
break
case 2:s="Key Repeat"
break
default:s=null}return s}}
A.m2.prototype={
X(){return"KeyEventDeviceType."+this.b}}
A.az.prototype={
is(){var s=this.e,r=B.d.cd(s,16),q=B.c.k9(s/4294967296)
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
hP(){var s,r=this.f
A:{if(r==null){s="<none>"
break A}if("\n"===r){s='"\\n"'
break A}if("\t"===r){s='"\\t"'
break A}if("\r"===r){s='"\\r"'
break A}if("\b"===r){s='"\\b"'
break A}if("\f"===r){s='"\\f"'
break A}s='"'+r+'"'
break A}return s},
iR(){var s=this.f
if(s==null)return""
return" (0x"+new A.a1(new A.cA(s),new A.m1(),t.e8.i("a1<E.E,c>")).aG(0," ")+")"},
l(a){var s=this,r=s.b.gkn(),q=B.d.cd(s.d,16),p=s.is(),o=s.hP(),n=s.iR(),m=s.r?", synthesized":""
return"KeyData("+r+", physical: 0x"+q+", logical: "+p+", character: "+o+n+m+")"}}
A.m1.prototype={
$1(a){return B.a.fi(B.d.cd(a,16),2,"0")},
$S:79}
A.mV.prototype={}
A.be.prototype={
X(){return"AppLifecycleState."+this.b}}
A.cH.prototype={
gc5(){var s=this.a,r=B.bw.h(0,s)
return r==null?s:r},
gbp(){var s=this.c,r=B.bF.h(0,s)
return r==null?s:r},
S(a,b){var s=this
if(b==null)return!1
if(s===b)return!0
return b instanceof A.cH&&b.gc5()===s.gc5()&&b.b==s.b&&b.gbp()==s.gbp()},
gD(a){return A.bI(this.gc5(),this.b,this.gbp(),B.i)},
l(a){var s=this,r=s.gc5(),q=s.b
if(q!=null&&q.length!==0)r+="_"+q
if(s.c!=null&&s.gbp().length!==0)r+="_"+A.a(s.gbp())
return r.charCodeAt(0)==0?r:r}}
A.cS.prototype={
l(a){return"ViewFocusEvent(viewId: "+this.a+", state: "+this.b.l(0)+", direction: "+this.c.l(0)+")"}}
A.h1.prototype={
X(){return"ViewFocusState."+this.b}}
A.e_.prototype={
X(){return"ViewFocusDirection."+this.b}}
A.bn.prototype={
X(){return"PointerChange."+this.b}}
A.bJ.prototype={
X(){return"PointerDeviceKind."+this.b}}
A.dP.prototype={
X(){return"PointerSignalKind."+this.b}}
A.ce.prototype={
l(a){return"PointerData(viewId: "+this.a+", x: "+A.a(this.x)+", y: "+A.a(this.y)+")"}}
A.cO.prototype={}
A.j4.prototype={}
A.eR.prototype={
X(){return"Brightness."+this.b}}
A.ib.prototype={
cj(a){var s,r,q,p
if(A.qG(a).gfb())return A.eC(4,a,B.k,!1)
s=this.b
if(s==null){s=v.G
r=s.window.document.querySelector("meta[name=assetBase]")
q=r==null?null:r.content
p=q==null
if(!p)s.window.console.warn("The `assetBase` meta tag is now deprecated.\nUse engineInitializer.initializeEngine(config) instead.\nSee: https://docs.flutter.dev/development/platform-integration/web/initialization")
s=this.b=p?"":q}return A.eC(4,s+"assets/"+a,B.k,!1)}}
A.dc.prototype={
X(){return"BrowserEngine."+this.b}}
A.bm.prototype={
X(){return"OperatingSystem."+this.b}}
A.ii.prototype={
gcV(){var s=this.b
return s===$?this.b=v.G.window.navigator.userAgent:s},
ga5(){var s,r,q,p=this,o=p.d
if(o===$){s=v.G.window.navigator.vendor
r=p.gcV()
q=p.jR(s,r.toLowerCase())
p.d!==$&&A.a3()
p.d=q
o=q}r=o
return r},
jR(a,b){if(a==="Google Inc.")return B.y
else if(a==="Apple Computer, Inc.")return B.q
else if(B.a.E(b,"Edg/"))return B.y
else if(a===""&&B.a.E(b,"firefox"))return B.u
A.q4("WARNING: failed to detect current browser engine. Assuming this is a Chromium-compatible browser.")
return B.y},
ga0(){var s,r,q=this,p=q.f
if(p===$){s=q.jS()
q.f!==$&&A.a3()
q.f=s
p=s}r=p
return r},
jS(){var s,r,q=v.G,p=q.window
p=p.navigator.platform
p.toString
s=p
if(B.a.F(s,"Mac")){q=q.window
q=q.navigator.maxTouchPoints
q=q==null?null:J.a9(q)
r=q
if((r==null?0:r)>2)return B.o
return B.r}else if(B.a.E(s.toLowerCase(),"iphone")||B.a.E(s.toLowerCase(),"ipad")||B.a.E(s.toLowerCase(),"ipod"))return B.o
else{q=this.gcV()
if(B.a.E(q,"Android"))return B.H
else if(B.a.F(s,"Linux"))return B.D
else if(B.a.F(s,"Win"))return B.I
else return B.ac}}}
A.pF.prototype={
$1(a){return this.fO(a)},
$0(){return this.$1(null)},
fO(a){var s=0,r=A.r(t.H)
var $async$$1=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:s=2
return A.k(A.pU(a),$async$$1)
case 2:return A.p(null,r)}})
return A.q($async$$1,r)},
$S:80}
A.pG.prototype={
$0(){var s=0,r=A.r(t.H),q=this
var $async$$0=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:q.a.$0()
s=2
return A.k(A.r5(),$async$$0)
case 2:q.b.$0()
return A.p(null,r)}})
return A.q($async$$0,r)},
$S:5}
A.no.prototype={}
A.q1.prototype={
$2(a,b){var s=$.C;(s==null?$.C=new A.Q(A.e([],t.a)):s).aF("Failed to initialize Design",a,b,null)},
$S:81}
A.f2.prototype={
br(){var s=0,r=A.r(t.H),q=1,p=[],o=this,n,m,l,k,j,i,h,g,f,e,d,c
var $async$br=A.t(function(a,a0){if(a===1){p.push(a0)
s=q}for(;;)switch(s){case 0:g=v.G
f=g.document.querySelector('meta[name="api-url"]')
e=f==null?null:f.getAttribute("content")
if(e==null)e=""
f=new A.bB(e,new A.aD(A.f1(0,0,!1),0,!1),A.dB(null,t.v))
o.a=f
f.c1()
f=o.a
f.d=o.gia()
$.hN().a.j(0,A.aB(t.J),f)
f=new A.id(o.a)
o.b=f
f.c1()
f=t.s
o.x=new A.fd(o.a,new A.j0(o),new A.j1(o),o.gey(),o.gir(),A.dz(t.N),A.e([],f),A.e([],f))
try{n=A.qF().gdh()
if(J.b1(n,"issue")!=null)o.r=J.b1(n,"issue")}catch(b){}i=g.document.getElementById("app")
if(i==null){f=g.document.body
f.toString
i=f}i.textContent=""
f=g.document.body
if(f==null)f=A.aZ(f)
f.style.backgroundColor="#f4f4f4"
f=g.document.body
if(f==null)f=A.aZ(f)
f.style.color="#262626"
h=g.window.localStorage.getItem("auth_token")
m=null
s=h!=null&&h.length!==0?2:3
break
case 2:q=5
s=8
return A.k(o.b.bz(),$async$br)
case 8:m=a0
q=1
s=7
break
case 5:q=4
d=p.pop()
g=g.window
l=g.localStorage.getItem("current_user")
if(l!=null)m=t.P.a(B.e.U(l,null))
s=7
break
case 4:s=1
break
case 7:case 3:s=m==null?9:11
break
case 9:o.er(i)
s=10
break
case 11:g=o.a4("div","office-shell","Loading Design\u2026")
g.style.cssText="padding:3rem 1.5rem;text-align:center;opacity:0.7;"
i.append(g)
q=13
s=16
return A.k(o.aM(),$async$br)
case 16:q=1
s=15
break
case 13:q=12
c=p.pop()
k=A.N(c)
o.y=A.a(k)
s=15
break
case 12:s=1
break
case 15:i.textContent=""
o.es(i,m)
case 10:return A.p(null,r)
case 1:return A.o(p.at(-1),r)}})
return A.q($async$br,r)},
ib(){var s,r=this.a
r===$&&A.a8()
r.cZ()
r=v.G
r.window.localStorage.removeItem("current_user")
s=r.document.getElementById("app")
if(s!=null){s.textContent=""
this.er(s)}},
a4(a,b,c){var s=v.G.document.createElement(a)
if(b!=null)s.className=b
if(c!=null)s.textContent=c
return s},
dZ(a,b){return this.a4(a,b,null)},
ar(a){return this.a4(a,null,null)},
au(a,b){return this.a4(a,null,b)},
bm(a,b){var s,r=v.G.document.getElementById("app"),q=r==null
if(!q){s=r.querySelector(".design-status")
if(s!=null)s.remove()}if(q)return
q=this.a4("div","design-status",a)
s=q.style
s.cssText="position:fixed;bottom:1rem;left:50%;transform:translateX(-50%);padding:0.5rem 1rem;border-radius:8px;font-size:0.82rem;background:"+(b?"#8c2f22":"#3d5a3a")+";color:#f4f4f4;box-shadow:0 2px 10px rgba(0,0,0,0.25);z-index:60;"
r.append(q)
A.aX(B.aM,new A.j_(r))},
ez(a){return this.bm(a,!1)},
aM(){var s=0,r=A.r(t.H),q=this,p,o,n,m,l
var $async$aM=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:m=q.a
m===$&&A.a8()
p=t.g
l=p
s=2
return A.k(m.ao("/pencraft/issues"),$async$aM)
case 2:m=l.a(b.h(0,"issues"))
if(m==null)m=B.f
o=t.f
m=J.al(m,o)
n=t.P
m=A.ad(m,new A.iJ(),m.$ti.i("d.E"),n)
m=A.P(m,A.i(m).i("d.E"))
q.d=m
l=p
s=3
return A.k(q.a.ao("/pencraft/docs"),$async$aM)
case 3:m=l.a(b.h(0,"docs"))
m=J.al(m==null?B.f:m,o)
n=A.ad(m,new A.iK(),m.$ti.i("d.E"),n)
m=A.P(n,A.i(n).i("d.E"))
q.f=m
if(q.r==null||!B.b.bS(q.d,new A.iL(q))){m=q.d
q.r=m.length===0?null:A.a(B.b.gY(m).h(0,"slug"))}s=4
return A.k(q.aZ(),$async$aM)
case 4:return A.p(null,r)}})
return A.q($async$aM,r)},
aZ(){var s=0,r=A.r(t.H),q,p=this,o,n
var $async$aZ=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:n=p.r
if(n==null){p.e=null
s=1
break}o=p.a
o===$&&A.a8()
s=3
return A.k(o.ao("/pencraft/issues/"+n),$async$aZ)
case 3:p.e=b
case 1:return A.p(q,r)}})
return A.q($async$aZ,r)},
er(a){var s,r,q=this,p=q.dZ("div","office-shell")
p.style.cssText="max-width:520px;margin:12vh auto;padding:0 1.5rem;text-align:center;"
s=q.au("h1","Design")
s.style.cssText="font-size:1.6rem;margin-bottom:0.5rem;"
p.append(s)
s=q.au("p","The flatplan workspace \u2014 proof sheets and press order for the next edition. Sign in to continue.")
s.style.cssText="opacity:0.7;margin-bottom:1.5rem;"
p.append(s)
r=q.a4("button","trellis-btn","Sign in")
A.w(r,"click",new A.iP(),!1)
p.append(r)
a.append(p)},
bk(a){var s
a.textContent=""
s=this.c
s.toString
this.es(a,s)},
es(b3,b4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7=this,a8="div",a9="slug",b0="button",b1="trellis-btn trellis-btn-sm",b2="click"
a7.c=b4
s=a7.dZ(a8,"office-shell design-shell")
s.style.cssText="display:flex;flex-direction:column;min-height:100vh;"
r=a7.ar("header")
r.style.cssText="display:flex;align-items:center;gap:1rem;flex-wrap:wrap;padding:0.75rem 1.25rem;border-bottom:1px solid rgba(0,0,0,0.12);"
q=a7.au("strong","Design")
q.style.cssText="font-size:1.1rem;"
r.append(q)
q=v.G
p=q.document.createElement("select")
p.style.cssText="padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.20);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;max-width:300px;"
for(o=a7.d,n=o.length,m=0;m<o.length;o.length===n||(0,A.D)(o),++m){l=o[m]
k=q.document.createElement("option")
k.value=A.a(l.h(0,a9))
j=A.a(l.h(0,"title"))
k.text=j+(J.B(l.h(0,"status"),"released")?" (released)":"")
if(A.a(l.h(0,a9))===a7.r)k.selected=!0
p.append(k)}A.w(p,"change",new A.iS(a7,p,b3),!1)
r.append(p)
i=a7.ar(a8)
i.style.cssText="display:flex;border:1px solid rgba(0,0,0,0.25);border-radius:6px;overflow:hidden;"
for(q=[B.c3,B.c8],m=0;m<2;++m){o={}
n=q[m]
o.a=null
h=n.b
o.a=h
j=a7.w
g=a7.au(b0,n.a)
n=g.style
n.cssText="font-size:0.75rem;padding:0.28rem 0.7rem;border:none;cursor:pointer;"+(j===h?"background:#3f3f46;color:#f4f4f4;":"background:transparent;color:inherit;opacity:0.65;")
A.w(g,b2,new A.iT(o,a7,b3),!1)
i.append(g)}i.title="Pages: each flatplan page as a sheet face \xb7 Fold: physical sheets with front/back pairing"
r.append(i)
q=a7.ar("span")
q.style.cssText="flex:1;"
r.append(q)
f=a7.a4(b0,b1,"Print / PDF")
f.style.cssText="font-size:0.78rem;"
A.w(f,b2,new A.iU(a7),!1)
r.append(f)
e=a7.a4(b0,b1,"Print fold order")
e.style.cssText="font-size:0.78rem;"
e.title="Print in press order: each sheet's front then back (1,12,2,11\u2026)"
A.w(e,b2,new A.iV(a7),!1)
r.append(e)
q=a7.x
q===$&&A.a8()
d=a7.a4(b0,b1,q.f?"Done editing":"Edit layout")
d.style.cssText="font-size:0.78rem;"
A.w(d,b2,new A.iW(a7,b3),!1)
r.append(d)
if(!a7.x.f&&a7.r!=null){c=a7.a4(b0,b1,"Copy link")
c.style.cssText="font-size:0.78rem;"
c.title="Copy a link that opens this flatplan directly"
A.w(c,b2,new A.iX(a7),!1)
r.append(c)}s.append(r)
b=a7.ar(a8)
b.style.cssText="flex:1;padding:1rem 1.25rem;"
s.append(b)
b3.append(s)
if(a7.y!=null){q=a7.ar(a8)
q.style.cssText="padding:0.75rem 1rem;border:1px solid crimson;border-radius:8px;color:crimson;font-size:0.85rem;margin-bottom:1rem;"
q.append(a7.au("span","Could not load: "+A.a(a7.y)))
o=a7.a4(b0,b1,"Retry")
o.style.cssText="margin-left:0.75rem;font-size:0.78rem;"
A.w(o,b2,new A.iY(a7,b3),!1)
q.append(o)
b.append(q)
return}q=a7.e
if(q==null){q=a7.au("p","Select an issue above.")
q.style.cssText="opacity:0.65;font-size:0.9rem;"
b.append(q)
return}q=t.T.a(q.h(0,"flatplan"))
a=q==null?null:q.v(0,t.N,t.z)
if(a==null)a=A.qq(B.a6,t.N,t.z)
a0=t.g.a(a.h(0,"pages"))
if(a0==null)a0=B.f
q=a7.x
if(q.f){o=A.a(a7.e.h(0,a9))
n=a7.e
n.toString
q.ky(b,o,n,a)
return}q=J.ap(a0)
if(q.gC(a0)){q=a7.au("p","This issue has no flatplan pages yet \u2014 lay it out in Office.")
q.style.cssText="opacity:0.65;font-size:0.9rem;"
b.append(q)
return}o=A.qh(a)
n=a7.e.h(0,"title")
n=A.a(n==null?"":n)
j=q.gk(a0)
a1=q.gk(a0)===1?"":"s"
a1=a7.au("p",n+" \xb7 "+o.b+" \xb7 "+j+" page"+a1)
a1.style.cssText="font-size:0.8rem;opacity:0.6;margin-bottom:0.75rem;"
b.append(a1)
a1=a7.f
j=a7.e
a2=A.qf(a1,j==null?A.y(t.N,t.z):j)
if(a7.w)b.append(A.vW(a0,a2,a))
else for(q=q.bx(a0,t.f),o=J.T(q.a),q=q.$ti,n=new A.b8(o,q.i("b8<1>")),q=q.c,j=t.N,a1=t.z,a3=a7.gey(),a4=0;n.m();a4=a5){a5=a4+1
a6=A.rR(q.a(o.gn()).v(0,j,a1),a2,a,a4)
A.vV(a6,a,a3)
b.append(a6)}A.qj(B.a0,new A.iZ(b),t.H)},
bg(a){return this.i2(a)},
i2(a){var s=0,r=A.r(t.H),q=1,p=[],o=this,n,m,l
var $async$bg=A.t(function(b,c){if(b===1){p.push(c)
s=q}for(;;)switch(s){case 0:q=3
s=6
return A.k(a.$0(),$async$bg)
case 6:q=1
s=5
break
case 3:q=2
l=p.pop()
n=A.N(l)
o.bm("Error: "+A.a(n),!0)
s=5
break
case 2:s=1
break
case 5:return A.p(null,r)
case 1:return A.o(p.at(-1),r)}})
return A.q($async$bg,r)},
bi(a){return this.iO(a)},
iN(){return this.bi(!1)},
iO(b0){var s=0,r=A.r(t.H),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9
var $async$bi=A.t(function(b1,b2){if(b1===1)return A.o(b2,r)
for(;;)switch(s){case 0:a8={}
a9=p.e
if(a9==null){s=1
break}o=t.T.a(a9.h(0,"flatplan"))
n=o==null?null:o.v(0,t.N,t.z)
if(n==null)n=A.qq(B.a6,t.N,t.z)
o=t.g
m=o.a(n.h(0,"pages"))
if(m==null)m=B.f
l=t.f
m=J.al(m,l)
m=A.ad(m,new A.iN(),m.$ti.i("d.E"),t.P)
k=A.P(m,A.i(m).i("d.E"))
if(k.length===0){p.bm("Nothing to print \u2014 the flatplan has no pages.",!0)
s=1
break}j=A.e([],t.Y)
if(b0){i=k.length
for(m=i-1,h=0;h<i;++h){g=m-h
if(g<=h)break
j.push(k[h])
j.push(k[g])}if((i&1)===1)j.push(k[i/2|0])}else B.b.P(j,k)
m=p.f
f=p.e
e=A.qf(m,f==null?A.y(t.N,t.z):f)
d=A.qh(n)
c=p.ar("style")
m=d.c
f=A.a(m)
b=d.a
c.textContent="@page{size:"+f+"in "+A.a(b)+"in;margin:0;}"
a=v.G
a0=a.document.head
if(a0!=null)a0.append(c)
a1=p.ar("div")
a1.className="flatplan-print"
for(a0=j.length,a2=t.N,a3=t.z,b="position:relative;width:"+f+"in;aspect-ratio:"+A.a(m/b)+";background:#fff;color:#222;border:1px solid #ccc;overflow:hidden;",a4=0;a4<j.length;j.length===a0||(0,A.D)(j),++a4){a5=j[a4]
a6=p.ar("div")
a6.className="fp-sheet"
a6.style.cssText=b
m=o.a(a5.h(0,"frames"))
m=J.al(m==null?B.f:m,l)
f=J.T(m.a)
m=m.$ti
a7=new A.b8(f,m.i("b8<1>"))
m=m.c
while(a7.m())a6.append(A.qg(m.a(f.gn()).v(0,a2,a3),e))
a1.append(a6)}o=a.document.body
if(o!=null)o.append(a1)
a1.style.display="block"
a1.style.position="fixed"
a1.style.left="-10000px"
a1.style.top="0"
a1.style.visibility="hidden"
s=3
return A.k(A.fe(a1),$async$bi)
case 3:a1.style.display=""
a1.style.position=""
a1.style.left=""
a1.style.top=""
a1.style.visibility=""
a8.a=!1
o=new A.iM(a8,a1,c)
a.window.addEventListener("afterprint",A.a0(new A.iO(o)))
A.aX(B.aN,o)
a.window.print()
case 1:return A.p(q,r)}})
return A.q($async$bi,r)}}
A.j0.prototype={
$0(){return this.a.f},
$S:37}
A.j1.prototype={
$0(){var s=v.G.document.getElementById("app")
if(s!=null&&this.a.c!=null)this.a.bk(s)},
$S:1}
A.j_.prototype={
$0(){var s=this.a.querySelector(".design-status")
if(s!=null)s.remove()},
$S:1}
A.iJ.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.iK.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.iL.prototype={
$1(a){return A.a(a.h(0,"slug"))===this.a.r},
$S:6}
A.iP.prototype={
$1(a){var s,r=v.G
r.window.__trellisPostAuthNext=r.window.location.pathname
s=r.document.getElementById("login-modal")
if(s!=null)s.remove()
r=r.document.body
if(r!=null)r.append(A.ze(B.a5))
return null},
$S:0}
A.iS.prototype={
$1(a){return this.fM(a)},
fM(a){var s=0,r=A.r(t.H),q=1,p=[],o=this,n,m,l,k
var $async$$1=A.t(function(b,c){if(b===1){p.push(c)
s=q}for(;;)switch(s){case 0:l=o.a
l.r=o.b.value
l.y=null
q=3
s=6
return A.k(l.aZ(),$async$$1)
case 6:q=1
s=5
break
case 3:q=2
k=p.pop()
n=A.N(k)
l.y=A.a(n)
s=5
break
case 2:s=1
break
case 5:l.bk(o.c)
return A.p(null,r)
case 1:return A.o(p.at(-1),r)}})
return A.q($async$$1,r)},
$S:14}
A.iT.prototype={
$1(a){var s=this.b
s.w=this.a.a
s.bk(this.c)},
$S:0}
A.iU.prototype={
$1(a){var s=this.a
return s.bg(new A.iR(s))},
$S:0}
A.iR.prototype={
$0(){return this.a.iN()},
$S:5}
A.iV.prototype={
$1(a){var s=this.a
return s.bg(new A.iQ(s))},
$S:0}
A.iQ.prototype={
$0(){return this.a.bi(!0)},
$S:5}
A.iW.prototype={
$1(a){var s=this.a,r=s.x
r===$&&A.a8()
if(r.f)r.B()
else r.f=!0
s.bk(this.b)},
$S:0}
A.iX.prototype={
$1(a){return this.fL(a)},
fL(a){var s=0,r=A.r(t.H),q=1,p=[],o=this,n,m,l,k,j,i
var $async$$1=A.t(function(b,c){if(b===1){p.push(c)
s=q}for(;;)switch(s){case 0:l=A.qF()
k=o.a
j=k.r
j.toString
n=l.ft(A.ab(["issue",j],t.N,t.z)).gcS()
q=3
s=6
return A.k(A.bV(v.G.window.navigator.clipboard.writeText(n),t.X),$async$$1)
case 6:k.ez("Flatplan link copied.")
q=1
s=5
break
case 3:q=2
i=p.pop()
k.bm("Could not copy \u2014 link: "+A.a(n),!0)
s=5
break
case 2:s=1
break
case 5:return A.p(null,r)
case 1:return A.o(p.at(-1),r)}})
return A.q($async$$1,r)},
$S:14}
A.iY.prototype={
$1(a){return this.fK(a)},
fK(a){var s=0,r=A.r(t.H),q=1,p=[],o=this,n,m,l,k
var $async$$1=A.t(function(b,c){if(b===1){p.push(c)
s=q}for(;;)switch(s){case 0:l=o.a
l.y=null
q=3
s=6
return A.k(l.aM(),$async$$1)
case 6:q=1
s=5
break
case 3:q=2
k=p.pop()
n=A.N(k)
l.y=A.a(n)
s=5
break
case 2:s=1
break
case 5:l.bk(o.b)
return A.p(null,r)
case 1:return A.o(p.at(-1),r)}})
return A.q($async$$1,r)},
$S:14}
A.iZ.prototype={
$0(){return A.fe(this.a)},
$S:5}
A.iN.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.iM.prototype={
$0(){var s=this.a
if(s.a)return
s.a=!0
this.b.remove()
this.c.remove()},
$S:1}
A.iO.prototype={
$1(a){return this.a.$0()},
$S:0}
A.Q.prototype={
fW(a){var s,r,q
this.a=a
B.b.q($.re().a)
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.D)(s),++q)s[q].kv()},
a8(a,b,c,d){if(this.a<=0)this.bf("DEBUG",a,b,c,d)},
b4(a,b,c,d){if(this.a<=1)this.bf("INFO",a,b,c,d)},
fF(a,b,c,d){if(this.a<=2)this.bf("WARN",a,b,c,d)},
aF(a,b,c,d){if(this.a<=3)this.bf("ERROR",a,b,c,d)},
bf(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i=new A.aD(Date.now(),0,!1).kR()
A.q4("[Trellis] ["+i+"] ["+a+"] "+b)
s=c==null
if(!s)A.q4("  Error: "+A.a(c))
r=d==null
if(!r)A.q4("  Stack trace: "+d.l(0))
s=s?null:J.b2(c)
q=new A.dD(i,a,b,e,s,r?null:d.l(0))
s=$.re()
p=s.a
p.push(q)
r=p.length
if(r>1000)B.b.b8(p,0,r-1000)
s.b.A(0,q)
for(s=this.b,r=s.length,p=t.K,o=t.X,n=v.G,m=0;m<s.length;s.length===r||(0,A.D)(s),++m){l=s[m]
l.j6(q.fC())
k=l.a
if(k===$){j=new n.BroadcastChannel("trellis:logger_stream")
l.a!==$&&A.a3()
l.a=j
k=j}k.postMessage(A.a7(A.qq(q.fC(),p,o)))}}}
A.n8.prototype={}
A.id.prototype={
bz(){var s=0,r=A.r(t.P),q,p=2,o=[],n=this,m,l,k,j,i,h,g
var $async$bz=A.t(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:p=4
s=7
return A.k(n.a.aT("/auth/me"),$async$bz)
case 7:m=b
l=B.e.U(m,null)
i=t.P.a(l)
n.b=i
k=v.G.window.localStorage
k.setItem("current_user",B.e.a3(i,null))
q=l
s=1
break
p=2
s=6
break
case 4:p=3
g=o.pop()
j=A.N(g)
i=A.ag("Failed to get current user: "+A.a(j))
throw A.b(i)
s=6
break
case 3:s=2
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$bz,r)},
c1(){var s,r=this.a
r.c1()
s=v.G.window.localStorage.getItem("current_user")
if(s!=null)this.b=t.P.a(B.e.U(s,null))
if(r.d==null)r.d=new A.ie(this)}}
A.ie.prototype={
$0(){var s,r,q=this.a,p=q.a,o=p.b!=null||q.b!=null
q.b=null
p.cZ()
q=v.G
s=q.window.localStorage
s.removeItem("current_user")
s.removeItem("p2p_token")
r=q.window.location.pathname
if(o&&B.a.F(r,"/dashboard"))q.window.location.href="/dashboard"},
$S:1}
A.nd.prototype={
dr(a){var s=this.a.h(0,A.aB(a))
if(s==null)throw A.b(A.b7("Service Locator: No instance registered for type "+A.aB(a).l(0)+". Make sure it is initialized in main.dart."))
return a.a(s)}}
A.mk.prototype={}
A.dD.prototype={
fC(){var s,r=this,q=A.y(t.N,t.z)
q.j(0,"timestamp",r.a)
q.j(0,"level",r.b)
q.j(0,"message",r.c)
s=r.d
if(s!=null)q.j(0,"source",s)
s=r.e
if(s!=null)q.j(0,"error",s)
s=r.f
if(s!=null)q.j(0,"stack_trace",s)
return q}}
A.nx.prototype={
l(a){return"UnauthorizedException: "+this.a}}
A.bB.prototype={
c1(){var s=v.G.window.localStorage
this.b=s.getItem("auth_token")
this.c=s.getItem("refresh_token")},
fn(a,b){var s=v.G.window.localStorage
if(a!=null){this.b=a
s.setItem("auth_token",a)}if(b!=null){this.c=b
s.setItem("refresh_token",b)}},
cZ(){this.c=this.b=null
var s=v.G.window.localStorage
s.removeItem("auth_token")
s.removeItem("refresh_token")},
aA(a,b,c){var s=!0
return this.iu(a,b,c)},
ee(a,b){return this.aA(a,b,null)},
iu(a,b,c){var s=0,r=A.r(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$aA=A.t(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:i=!0
p=4
s=7
return A.k(n.cO(a,b,c),$async$aA)
case 7:k=e
q=k
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
k=A.N(h)
s=k instanceof A.hi?8:10
break
case 8:m=k
s=m.a===401&&i?11:12
break
case 11:s=13
return A.k(n.hs(),$async$aA)
case 13:l=e
s=l?14:15
break
case 14:s=16
return A.k(n.cO(a,b,c),$async$aA)
case 16:q=e
s=1
break
case 15:k=n.d
if(k!=null)k.$0()
throw A.b(new A.nx(m.b))
case 12:throw A.b(A.ag("HTTP "+m.a+": "+m.b))
s=9
break
case 10:throw h
case 9:s=6
break
case 3:s=2
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$aA,r)},
cO(a,b,c){return this.bn(new A.hZ(this,a,b,c),t.N)},
iS(a,b){return this.cO(a,b,null)},
cN(){var s,r,q=this,p=q.w
for(;;){if(!(!p.gC(0)&&q.f<4))break
s=Date.now()
r=q.r
s=A.ja(0-r.b,s-r.a).a
if(s<4e4){A.aX(new A.aE(4e4-s),q.giQ())
return}++q.f
q.r=new A.aD(Date.now(),0,!1)
p.fs().bW()}},
bn(a,b){return this.j9(a,b,b)},
j9(a,b,c){var s=0,r=A.r(c),q,p=2,o=[],n=[],m=this,l
var $async$bn=A.t(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:l=new A.F($.A,t.D)
m.w.bG(new A.aA(l,t.h))
m.cN()
s=3
return A.k(l,$async$bn)
case 3:p=4
s=7
return A.k(a.$0(),$async$bn)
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
m.cN()
s=n.pop()
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$bn,r)},
iT(a,b,c){var s,r=new A.F($.A,t.cK),q=new A.aA(r,t.fd),p=new v.G.XMLHttpRequest()
p.open(a,b)
p.timeout=3e4
p.setRequestHeader("Accept","application/json")
s=this.b
if(s!=null)p.setRequestHeader("Authorization","Bearer "+s)
s=c!=null
if(s)p.setRequestHeader("Content-Type","application/json")
p.onload=A.a0(new A.hW(p,b,q))
p.onerror=A.a0(new A.hX(b,q))
p.ontimeout=A.a0(new A.hY(b,q))
if(s)p.send(B.e.a3(c,null))
else p.send()
return r},
hs(){var s,r=this.e
if(r!=null)return r.a
r=new A.F($.A,t.ek)
s=new A.aA(r,t.co)
this.e=s
new A.hV(this,s).$0()
return r},
aT(a){return this.fP(a)},
fP(a){var s=0,r=A.r(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$aT=A.t(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.C
if(i==null)i=$.C=new A.Q(A.e([],t.a))
i.a8("API Request: GET "+j,null,null,null)
p=4
s=7
return A.k(n.ee("GET",j),$async$aT)
case 7:i=c
q=i
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
m=A.N(h)
l=A.aK(h)
i=$.d9()
i.a.aF("GET request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$aT,r)},
aR(a,b){return this.kz(a,b)},
kz(a,b){var s=0,r=A.r(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$aR=A.t(function(c,d){if(c===1){o.push(d)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.C
if(i==null)i=$.C=new A.Q(A.e([],t.a))
i.a8("API Request: POST "+j,null,null,null)
p=4
s=7
return A.k(n.aA("POST",j,b),$async$aR)
case 7:i=d
q=i
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
m=A.N(h)
l=A.aK(h)
i=$.d9()
i.a.aF("POST request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$aR,r)},
c7(a,b){return this.kE(a,b)},
kE(a,b){var s=0,r=A.r(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$c7=A.t(function(c,d){if(c===1){o.push(d)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.C
if(i==null)i=$.C=new A.Q(A.e([],t.a))
i.a8("API Request: PUT "+j,null,null,null)
p=4
s=7
return A.k(n.aA("PUT",j,b),$async$c7)
case 7:i=d
q=i
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
m=A.N(h)
l=A.aK(h)
i=$.d9()
i.a.aF("PUT request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$c7,r)},
bY(a){return this.jQ(a)},
jQ(a){var s=0,r=A.r(t.N),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$bY=A.t(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:j=n.a+a
i=$.C
if(i==null)i=$.C=new A.Q(A.e([],t.a))
i.a8("API Request: DELETE "+j,null,null,null)
p=4
s=7
return A.k(n.ee("DELETE",j),$async$bY)
case 7:i=c
q=i
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
m=A.N(h)
l=A.aK(h)
i=$.d9()
i.a.aF("DELETE request failed",m,l,i.b)
throw h
s=6
break
case 3:s=2
break
case 6:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$bY,r)},
dq(a,b,c){return this.kU(a,b,c)},
kU(a,b,c){var s=0,r=A.r(t.N),q,p=this,o,n,m,l,k,j
var $async$dq=A.t(function(d,e){if(d===1)return A.o(e,r)
for(;;)switch(s){case 0:k=p.a+a
j=$.C
if(j==null)j=$.C=new A.Q(A.e([],t.a))
j.a8("API Request: POST "+k,null,null,null)
j=new A.F($.A,t.cK)
o=new A.aA(j,t.fd)
n=v.G
m=new n.XMLHttpRequest()
l=new n.FormData()
l.append(c,b)
m.open("POST",k)
m.timeout=12e4
m.setRequestHeader("Accept","application/json")
n=p.b
if(n!=null)m.setRequestHeader("Authorization","Bearer "+n)
m.onload=A.a0(new A.i_(m,k,o))
m.onerror=A.a0(new A.i0(k,o))
m.ontimeout=A.a0(new A.i1(k,o))
m.send(l)
q=j
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$dq,r)},
ao(a){return this.fQ(a)},
fQ(a){var s=0,r=A.r(t.P),q,p=this,o,n
var $async$ao=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:o=t.P
n=B.e
s=3
return A.k(p.aT(a),$async$ao)
case 3:q=o.a(n.U(c,null))
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$ao,r)},
bA(a){return this.fR(a)},
fR(a){var s=0,r=A.r(t.j),q,p=this,o,n
var $async$bA=A.t(function(b,c){if(b===1)return A.o(c,r)
for(;;)switch(s){case 0:o=t.j
n=B.e
s=3
return A.k(p.aT(a),$async$bA)
case 3:q=o.a(n.U(c,null))
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$bA,r)},
bv(a,b){return this.kA(a,b)},
kA(a,b){var s=0,r=A.r(t.P),q,p=this,o,n,m
var $async$bv=A.t(function(c,d){if(c===1)return A.o(d,r)
for(;;)switch(s){case 0:n=t.P
m=B.e
s=3
return A.k(p.aR(a,b),$async$bv)
case 3:o=n.a(m.U(d,null))
if(typeof o.h(0,"token")=="string"&&typeof o.h(0,"refresh_token")=="string"){p.fn(A.aP(o.h(0,"token")),A.aP(o.h(0,"refresh_token")))
if(t.f.b(o.h(0,"user")))v.G.window.localStorage.setItem("current_user",B.e.a3(o.h(0,"user"),null))}q=o
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$bv,r)},
c8(a,b){return this.kF(a,b)},
kF(a,b){var s=0,r=A.r(t.P),q,p=this,o,n
var $async$c8=A.t(function(c,d){if(c===1)return A.o(d,r)
for(;;)switch(s){case 0:o=t.P
n=B.e
s=3
return A.k(p.c7(a,b),$async$c8)
case 3:q=o.a(n.U(d,null))
s=1
break
case 1:return A.p(q,r)}})
return A.q($async$c8,r)}}
A.hZ.prototype={
$0(){var s=this
return s.a.iT(s.b,s.c,s.d)},
$S:87}
A.hW.prototype={
$1(a){var s,r=this.a,q=r.status,p=$.C
if(p==null)p=$.C=new A.Q(A.e([],t.a))
p.a8("API Response: "+this.b+" (status: "+A.a(q)+")",null,null,null)
p=q>=200&&q<300
s=this.c
if(p)s.aD(r.responseText)
else s.aE(new A.hi(q,r.responseText))},
$S:2}
A.hX.prototype={
$1(a){var s=$.C
if(s==null)s=$.C=new A.Q(A.e([],t.a))
s.a8("API Response: "+this.a+" (status: 500)","Network request failed entirely",null,null)
this.b.aE(new A.bO(u.y))},
$S:2}
A.hY.prototype={
$1(a){var s=$.C
if(s==null)s=$.C=new A.Q(A.e([],t.a))
s.a8("API Response: "+this.a+" (status: 0)","Request timed out",null,null)
this.b.aE(new A.bO("Request timed out \u2014 please try again."))},
$S:2}
A.hV.prototype={
$0(){var s=0,r=A.r(t.b),q,p=2,o=[],n=[],m=this,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3
var $async$$0=A.t(function(a4,a5){if(a4===1){o.push(a5)
s=p}for(;;)switch(s){case 0:p=3
l=0,e=m.a,d=v.G,c=m.b,b=e.a+"/auth/refresh",a=t.P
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
return A.k(e.iS("POST",b),$async$$0)
case 13:h=a5
e.b=i
g=a.a(B.e.U(h,null))
e.fn(A.bT(J.b1(g,"token")),A.bT(J.b1(g,"refresh_token")))
a0=$.d9()
a1=a0.a
if(a1.a<=1)a1.bf("INFO","Access token refreshed",null,null,a0.b)
a0=c.a
if((a0.a&30)!==0)A.av(A.b7("Future already completed"))
a0.aK(!0)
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
case 8:d=$.d9()
d.a.fF("Token refresh failed",null,null,d.b)
e.cZ()
c.aD(!1)
n.push(5)
s=4
break
case 3:n=[2]
case 4:p=2
m.a.e=null
s=n.pop()
break
case 5:case 1:return A.p(q,r)
case 2:return A.o(o.at(-1),r)}})
return A.q($async$$0,r)},
$S:29}
A.i_.prototype={
$1(a){var s,r=this.a,q=r.status,p=A.a(q),o=$.C
if(o==null)o=$.C=new A.Q(A.e([],t.a))
o.a8("API Response: "+this.b+" (status: "+p+")",null,null,null)
o=q>=200&&q<300
s=this.c
if(o)s.aD(r.responseText)
else s.aE(new A.bO("HTTP "+p+": "+A.a(r.responseText)))},
$S:2}
A.i0.prototype={
$1(a){var s=$.C
if(s==null)s=$.C=new A.Q(A.e([],t.a))
s.a8("API Response: "+this.a+" (status: 500)","Network request failed entirely",null,null)
this.b.aE(new A.bO(u.y))},
$S:2}
A.i1.prototype={
$1(a){var s=$.C
if(s==null)s=$.C=new A.Q(A.e([],t.a))
s.a8("API Response: "+this.a+" (status: 0)","Upload timed out",null,null)
this.b.aE(new A.bO("Upload timed out \u2014 please try again."))},
$S:2}
A.hi.prototype={
l(a){return"HTTP "+this.a+": "+this.b}}
A.h3.prototype={
kv(){var s
try{v.G.window.localStorage.removeItem("ui_logs")}catch(s){}},
j6(a){var s,r,q,p
try{s=v.G.window.localStorage
r=s.getItem("ui_logs")
q=r!=null?t.j.a(B.e.U(r,null)):[]
J.cv(q,a)
if(J.W(q)>1000)J.rz(q,0,J.W(q)-1000)
s.setItem("ui_logs",B.e.a3(q,null))}catch(p){}},
$it2:1}
A.lx.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.ly.prototype={
$2$withBack(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this,g="div",f=A.ao(g,null)
f.style.cssText="margin:0 auto 1.5rem;max-width:1300px;"
s=h.a
r=""+(a+1)
r=A.ao(g,b?"Sheet "+r+" \u2014 front: page "+r+" \xb7 back: page "+(s-a):"Unpaired page "+r+" \u2014 add a page to pair it")
r.style.cssText="font-size:0.78rem;font-weight:600;opacity:0.65;margin-bottom:0.4rem;text-align:center;"
f.append(r)
q=A.ao(g,null)
q.style.cssText="display:flex;gap:1rem;justify-content:center;flex-wrap:wrap;"
r=A.e([new A.R("front",a)],t.aK)
if(b)r.push(new A.R("back",s-1-a))
s=r.length
p=h.b
o=h.c
n=h.d
m=0
for(;m<r.length;r.length===s||(0,A.D)(r),++m){l=r[m]
k=l.b
j=A.ao(g,null)
j.style.cssText="flex:0 1 620px;min-width:280px;"
l=A.ao(g,l.a.toUpperCase())
l.style.cssText="font-size:0.62rem;font-weight:700;letter-spacing:0.06em;opacity:0.45;text-align:center;margin-bottom:0.3rem;"
j.append(l)
i=A.rR(p[k],o,n,k)
i.style.margin="0 auto 0.5rem"
j.append(i)
q.append(j)}f.append(q)
h.e.append(f)},
$S:88}
A.lz.prototype={
$1(a){var s=this.a.h(0,a)
return typeof s=="number"?s:0},
$S:39}
A.lA.prototype={
$1(a){var s=this.a.h(0,a)
return A.a(s==null?"":s)},
$S:13}
A.fd.prototype={
G(){if(this.cx>0)return
this.c.$0()},
B(){var s=this
s.f=!1
s.r=null
s.z=s.y=-1
s.Q.q(0)
B.b.q(s.as)
B.b.q(s.at)
s.ax=null
s.ay=!1
s.CW=1
s.cx=0},
eu(a){var s=this
s.ay=!0
s.r=t.f.a(B.e.U(a,null)).v(0,t.N,t.z)
s.z=s.y=-1
s.Q.q(0)
s.G()},
eF(){var s,r=this,q=r.as
if(q.length===0)return
s=r.at
s.push(B.e.a3(r.r,null))
if(s.length>50)B.b.b7(s,0)
r.eu(q.pop())},
cP(){var s,r,q=this,p=q.at
if(p.length===0)return
s=q.as
r=q.r
r.toString
s.push(B.e.a3(r,null))
if(s.length>50)B.b.b7(s,0)
q.eu(p.pop())},
hu(){var s,r=this
if(r.ch)return
r.ch=!0
s=v.G
s.document.addEventListener("keydown",A.a0(new A.jA(r)))
s.document.addEventListener("wheel",A.a0(new A.jB(r)),{passive:!1})},
b0(a){var s=B.c.T(a,0.25,2.5)
this.CW=s
this.CW=B.c.ae(s*10)/10
this.G()},
bN(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=null,c=e.r
if(c==null||e.y<0)return
s=t.g
r=s.a(c.h(0,"pages"))
if(r==null)r=B.f
q=t.f
r=J.al(r,q)
p=t.P
r=A.ad(r,new A.kY(),r.$ti.i("d.E"),p)
o=A.P(r,A.i(r).i("d.E"))
r=e.y
if(r>=o.length)return
s=s.a(o[r].h(0,"frames"))
s=J.al(s==null?B.f:s,q)
p=A.ad(s,new A.kZ(),s.$ti.i("d.E"),p)
n=A.P(p,A.i(p).i("d.E"))
s=e.z
m=s>=0&&s<n.length?n[s]:d
for(s=n.length,r=e.Q,l=!1,k=0;k<n.length;n.length===s||(0,A.D)(n),++k){j=n[k]
if(j!==m&&!r.E(0,A.a(j.h(0,"id"))))continue
q=A.O(j.h(0,"w"))
i=q==null?d:q
if(i==null)i=10
q=A.O(j.h(0,"h"))
h=q==null?d:q
if(h==null)h=10
q=A.O(j.h(0,"x"))
if(q==null)q=d
g=B.c.T((q==null?0:q)+a,0,100-i)
q=A.O(j.h(0,"y"))
if(q==null)q=d
f=B.c.T((q==null?0:q)+b,0,100-h)
q=A.O(j.h(0,"x"))
if(g===(q==null?d:q)){q=A.O(j.h(0,"y"))
q=f!==(q==null?d:q)}else q=!0
if(q){j.j(0,"x",g)
j.j(0,"y",f)
l=!0}}if(l)e.G()},
az(a){return this.i3(a)},
i3(a){var s=0,r=A.r(t.H),q=1,p=[],o=this,n,m,l
var $async$az=A.t(function(b,c){if(b===1){p.push(c)
s=q}for(;;)switch(s){case 0:q=3
s=6
return A.k(a.$0(),$async$az)
case 6:q=1
s=5
break
case 3:q=2
l=p.pop()
n=A.N(l)
o.d.$2("Error: "+A.a(n),!0)
s=5
break
case 2:s=1
break
case 5:return A.p(null,r)
case 1:return A.o(p.at(-1),r)}})
return A.q($async$az,r)},
ht(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0="frames",a1=t.N,a2=A.dz(a1)
for(s=a3.length,r=t.f,q=t.g,p=0;p<a3.length;a3.length===s||(0,A.D)(a3),++p){o=q.a(a3[p].h(0,a0))
o=J.T(o==null?B.f:o)
while(o.m()){n=o.gn()
if(r.b(n)&&A.a(n.h(0,"type"))==="doc"){m=n.h(0,"ref")
l=A.a(m==null?"":m)
if(l.length!==0)a2.A(0,l)}}}s=q.a(a5.h(0,"resolved"))
s=J.T(s==null?B.f:s)
o=t.z
m=t.P
k=0
while(s.m()){l=s.gn()
if(!r.b(l))continue
j=l.h(0,"slug")
i=A.a(j==null?"":j)
if(i.length===0||i==="null"||a2.E(0,i))continue
j=a3.length
p=0
for(;;){if(!(p<a3.length)){h=null
g=-1
break}f=a3[p]
e=q.a(f.h(0,a0))
d=J.W(e==null?B.f:e)
if(d<6){g=d
h=f
break}a3.length===j||(0,A.D)(a3);++p}if(h==null){h=A.ab(["id","p"+Date.now(),"frames",[]],a1,o)
B.b.A(a3,h)
g=0}c=B.d.ah(g,2)
b=B.d.aC(g,2)
j=q.a(h.h(0,a0))
j=J.al(j==null?[]:j,r)
j=A.ad(j,new A.jz(),j.$ti.i("d.E"),m)
a=A.P(j,A.i(j).i("d.E"))
j=Date.now()
e=c===0?4:52
a.push(A.ab(["id","f"+j+k,"type","doc","ref",i,"x",e,"y",4+b*31,"w",44,"h",28],a1,o))
h.j(0,a0,a)
a2.A(0,i);++k}if(k>0)a4.j(0,"pages",a3)
return k},
hX(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g=A.e([],t.s),f=A.dz(t.N)
for(s=b.length,r=t.f,q=t.g,p=0;p<b.length;b.length===s||(0,A.D)(b),++p){o=b[p]
if(!r.b(o))continue
n=q.a(o.h(0,"frames"))
n=J.T(n==null?B.f:n)
while(n.m()){m=n.gn()
if(r.b(m)&&A.a(m.h(0,"type"))==="doc"){l=m.h(0,"ref")
k=A.a(l==null?"":l)
if(k.length!==0)f.A(0,k)}}}s=q.a(a.h(0,"resolved"))
s=J.T(s==null?B.f:s)
while(s.m()){j=s.gn()
if(r.b(j))f.A(0,A.a(j.h(0,"slug")))}for(s=A.tz(f,f.r,f.$ti.c),r=s.$ti.c;s.m();){n=s.d
i=c.h(0,n==null?r.a(n):n)
if(i==null)continue
n=q.a(i.h(0,"media"))
n=J.T(n==null?B.f:n)
while(n.m()){h=A.a(n.gn())
if(h.length!==0&&h!=="null"&&!B.b.E(g,h))g.push(h)}}return g},
bM(){var s=0,r=A.r(t.H),q=1,p=[],o=this,n,m,l,k,j
var $async$bM=A.t(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:q=3
s=6
return A.k(o.a.ao("/pencraft/flatplan-templates"),$async$bM)
case 6:n=b
l=t.g.a(J.b1(n,"templates"))
if(l==null)l=B.f
l=J.al(l,t.f)
l=A.ad(l,new A.kO(),l.$ti.i("d.E"),t.P)
l=A.P(l,A.i(l).i("d.E"))
o.w=l
q=1
s=5
break
case 3:q=2
j=p.pop()
m=A.N(j)
o.d.$2("Could not load flatplan templates: "+A.a(m),!0)
o.w=B.p
s=5
break
case 2:s=1
break
case 5:return A.p(null,r)
case 1:return A.o(p.at(-1),r)}})
return A.q($async$bM,r)},
bL(){var s=0,r=A.r(t.H),q=1,p=[],o=this,n,m,l,k,j
var $async$bL=A.t(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:q=3
s=6
return A.k(o.a.ao("/pencraft/brand-kits"),$async$bL)
case 6:n=b
l=t.g.a(J.b1(n,"brand_kits"))
if(l==null)l=B.f
l=J.al(l,t.f)
l=A.ad(l,new A.kN(),l.$ti.i("d.E"),t.P)
l=A.P(l,A.i(l).i("d.E"))
o.x=l
q=1
s=5
break
case 3:q=2
j=p.pop()
m=A.N(j)
o.d.$2("Could not load brand kits: "+A.a(m),!0)
o.x=B.p
s=5
break
case 2:s=1
break
case 5:return A.p(null,r)
case 1:return A.o(p.at(-1),r)}})
return A.q($async$bL,r)},
ky(d4,d5,d6,d7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5=this,c6=null,c7="div",c8="span",c9="button",d0="trellis-btn trellis-btn-sm",d1="trellis-btn",d2="change",d3="click"
if(c5.r==null){c5.r=t.f.a(B.e.U(B.e.a3(d7,c6),c6)).v(0,t.N,t.z)
B.b.q(c5.as)
B.b.q(c5.at)
c5.ax=null
c5.ay=!1
c5.Q.q(0)}s=c5.r
s.toString
r=B.e.a3(s,c6)
if(c5.ay)c5.ay=!1
else{q=c5.ax
if(q!=null&&q!==r){p=c5.as
p.push(q)
if(p.length>50)B.b.b7(p,0)
B.b.q(c5.at)}}c5.ax=r
c5.hu()
o=t.g.a(s.h(0,"pages"))
if(o==null)o=[]
n=A.qf(c5.b.$0(),d6)
m=new A.lr(o)
l=A.j(c7,c6,c6)
l.style.cssText="display:flex;gap:0.4rem;align-items:center;flex-wrap:wrap;margin-bottom:0.6rem;"
q=A.j(c8,c6,"Drag frames to move \xb7 corner handle resizes \xb7 click to edit \xb7 arrows nudge")
q.style.cssText="font-size:0.78rem;opacity:0.65;margin-right:0.4rem;"
l.append(q)
q=A.j(c8,c6,"Sheet")
q.style.cssText="font-size:0.78rem;opacity:0.65;"
l.append(q)
q=s.h(0,"size")
k=A.a(q==null?"bmh_fold":q)
j=B.C.I(k)
q=v.G
i=q.document.createElement("select")
i.style.cssText=u.v
for(p=new A.d_(B.C.ga9().a());p.m();){h=p.b
g=q.document.createElement("option")
f=h.a
g.value=f
g.text=A.a(h.b.h(0,"label"))
h=j&&k===f
g.selected=h
i.append(g)}e=q.document.createElement("option")
e.value="custom"
e.text="Custom size\u2026"
p=!j
e.selected=p
i.append(e)
A.w(i,d2,new A.l9(c5,i,s),!1)
l.append(i)
if(p){p=t.T.a(s.h(0,"sheet"))
d=p==null?c6:p.v(0,t.N,t.z)
if(d==null)d=B.B
for(p=[B.ce,B.cf],c=0;c<2;++c){h={}
f=p[c]
h.a=h.b=null
b=f.a
h.b=b
a=h.a=f.c
a0=q.document.createElement("input")
a0.type="number"
a0.step="0.1"
a0.min="0.1"
a1=A.O(d.h(0,b))
if(a1==null)a1=c6
a0.value=A.a(a1==null?a:a1)
a0.style.cssText="padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;font-size:0.78rem;width:64px;padding:0.2rem 0.35rem;"
a0.title="sheet "+f.b
A.w(a0,d2,new A.la(h,c5,s,a0,d),!1)
l.append(a0)}a2=q.document.createElement("select")
a2.style.cssText=u.v
for(p=["in","mm","cm","pt","px"],c=0;c<5;++c){a3=p[c]
g=q.document.createElement("option")
g.value=a3
g.text=a3
h=d.h(0,"unit")
g.selected=A.a(h==null?"in":h)===a3
a2.append(g)}A.w(a2,d2,new A.lb(c5,s,a2),!1)
l.append(a2)}for(p=["doc","asset","text","shape"],c=0;c<4;++c){a4=p[c]
a5=A.j(c9,d0,"+ "+a4)
a5.style.cssText="font-size:0.72rem;"
A.w(a5,d3,new A.li(c5,m,s,a4),!1)
l.append(a5)}a6=A.j(c9,d0,"Auto-place docs")
a6.style.cssText="font-size:0.72rem;"
a6.title="Place issue documents not yet on the flatplan, in assembly order"
A.w(a6,d3,new A.lj(c5,m,s,d6),!1)
l.append(a6)
if(c5.w==null)c5.bM().af(new A.lk(c5),t.H)
a7=q.document.createElement("select")
a7.style.cssText="padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;font-size:0.78rem;max-width:11rem;"
p=q.document.createElement("option")
p.value=""
p.text="Templates\u2026"
a7.append(p)
p=c5.w
if(p==null)p=B.p
h=p.length
c=0
for(;c<p.length;p.length===h||(0,A.D)(p),++c){a4=p[c]
f=q.document.createElement("option")
f.value=A.a(a4.h(0,"slug"))
a=a4.h(0,"name")
f.text=A.a(a==null?a4.h(0,"slug"):a)
a7.append(f)}A.w(a7,d2,new A.ll(c5,a7,s,o),!1)
l.append(a7)
a8=A.j(c9,d0,"Save as template")
a8.style.cssText="font-size:0.72rem;"
a8.title="Store the current layout as a reusable template"
A.w(a8,d3,new A.lm(c5,s),!1)
l.append(a8)
a9=A.j(c9,d0,"\u2715 template")
a9.style.cssText="font-size:0.72rem;"
a9.title="Delete the selected template (admin only)"
A.w(a9,d3,new A.ln(c5,a7),!1)
l.append(a9)
b0=A.j(c9,d0,"+ page")
b0.style.cssText="font-size:0.72rem;"
A.w(b0,d3,new A.lo(c5,m,s),!1)
l.append(b0)
for(q=[new A.cq("\u21b6 undo",c5.gjb(),"Undo (Ctrl+Z)"),new A.cq("\u21b7 redo",c5.giW(),"Redo (Ctrl+Shift+Z)")],p=c5.as,h=c5.at,c=0;c<2;++c){f={}
a=q[c]
f.a=null
b1=a.a
f.a=a.b
a5=A.j(c9,d0,b1)
a5.style.cssText="font-size:0.72rem;"
a5.title=a.c
if(!(p.length===0&&B.a.E(b1,"undo")))a=h.length===0&&B.a.E(b1,"redo")
else a=!0
a5.disabled=a
A.w(a5,d3,new A.lp(f),!1)
l.append(a5)}b2=A.j(c9,d0,"\u2212")
b2.style.cssText="font-size:0.72rem;"
A.w(b2,d3,new A.lc(c5),!1)
l.append(b2)
q=A.j(c8,c6,""+B.c.ae(c5.CW*100)+"%")
q.style.cssText="font-size:0.75rem;opacity:0.7;min-width:2.6rem;text-align:center;"
l.append(q)
b3=A.j(c9,d0,"+")
b3.style.cssText="font-size:0.72rem;"
A.w(b3,d3,new A.ld(c5),!1)
l.append(b3)
b4=A.j(c9,d0,"fit")
b4.style.cssText="font-size:0.72rem;"
b4.title="Reset zoom to 100%"
A.w(b4,d3,new A.le(c5),!1)
l.append(b4)
q=A.j(c8,c6,c6)
q.style.cssText="flex:1;"
l.append(q)
b5=A.j(c9,d1,"Save flatplan")
b5.style.cssText="font-size:0.85rem;"
A.w(b5,d3,new A.lf(c5,d5,s),!1)
b6=A.j(c9,d1,"Cancel")
b6.style.cssText="font-size:0.85rem;opacity:0.7;"
A.w(b6,d3,new A.lg(c5),!1)
l.append(b5)
l.append(b6)
d4.append(l)
b7=m.$0()
q=J.ap(b7)
if(q.gk(b7)===0){s=A.j("p",c6,"No pages \u2014 add one above.")
s.style.cssText="opacity:0.65;font-size:0.9rem;"
d4.append(s)
return d4}b8=A.j(c7,c6,c6)
p=b8.style
p.cssText="width:270px;flex-shrink:0;min-height:0;display:flex;flex-direction:column;gap:0.9rem;overflow-y:auto;position:sticky;top:0;max-height:75vh;"
b9=new A.lq(c5,m).$0()
if(b9!=null){c0=c5.hY(b9,n,m.$0(),c5.gfu(),c5.hX(d6,m.$0(),n))
c0.style.marginBottom="0"
b8.append(c0)}p=c5.gfu()
b8.append(c5.io(b7,s,p,!1))
c1=A.j(c7,c6,c6)
h=c1.style
h.cssText="display:flex;gap:0.9rem;align-items:flex-start;"
c2=A.j(c7,c6,c6)
h=c2.style
h.cssText="flex:1;min-width:0;min-height:0;overflow:auto;max-height:75vh;border:1px solid rgba(0,0,0,0.2);border-radius:8px;padding:0.6rem;"
c3=A.j(c7,c6,c6)
h=c3.style
f=c5.CW
h.cssText="transform:scale("+A.a(f)+");transform-origin:top left;width:"+B.c.aS(100/f,1)+"%;"
for(c4=0;c4<q.gk(b7);++c4)c3.append(c5.hZ(q.h(b7,c4),n,s,c4,m.$0(),p))
c2.append(c3)
c1.append(c2)
c1.append(b8)
d4.append(c1)
A.qj(B.a0,new A.lh(d4),t.H)
return d4},
io(a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e="div",d=null,c="type",b=new A.kK(),a=A.j(e,d,d)
a.style.cssText="width:100%;flex-shrink:0;border:1px solid rgba(0,0,0,0.25);border-radius:8px;padding:0.5rem 0.6rem;font-size:0.78rem;background:rgba(0,0,0,0.04);"
s=A.j(e,d,"Layers")
s.style.cssText="font-weight:700;font-size:0.8rem;margin-bottom:0.35rem;"
a.append(s)
for(s=t.f,r=t.P,q=t.g,p=0;p<a0.length;++p){o=q.a(a0[p].h(0,"frames"))
o=J.al(o==null?B.f:o,s)
o=A.ad(o,new A.kF(),o.$ti.i("d.E"),r)
n=A.P(o,A.i(o).i("d.E"))
if(n.length===0)continue
o=A.j(e,d,"Page "+(p+1))
o.style.cssText="font-size:0.66rem;font-weight:700;opacity:0.55;text-transform:uppercase;letter-spacing:0.05em;margin:0.55rem 0 0.15rem;"
a.append(o)
for(m=n.length-1;m>=0;--m){l=n[m]
k=f.y===p&&f.z===m
j=A.j(e,d,d)
o=j.style
o.cssText="display:flex;align-items:center;gap:0.2rem;padding:0.18rem 0.3rem;border-radius:4px;cursor:pointer;"+(k?"background:rgba(43,108,176,0.16);":"")
o=A.j("span",d,b.$1(A.a(l.h(0,c))))
o.style.cssText="width:0.95rem;text-align:center;opacity:0.65;"
j.append(o)
o=l.h(0,"caption")
if(o==null)o=l.h(0,"text")
if(o==null)o=l.h(0,"ref")
i=A.a(o==null?"":o)
o=i.length
if(o===0){o=l.h(0,c)
h=A.a(o==null?"?":o)}else{g=A.a(l.h(0,c))
o=o>20?B.a.p(i,0,20)+"\u2026":i
h=g+": "+o}o=A.j("span",d,h)
o.style.cssText="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;"
j.append(o)
o=new A.kL(j)
o.$2("\u25b2",new A.kG(f,m,n,a0,p,l))
o.$2("\u25bc",new A.kH(f,m,a0,p,l))
o.$2("\u2715",new A.kI(f,a0,p,l,m))
A.w(j,"click",new A.kJ(f,p,m),!1)
a.append(j)}}return a},
hY(f3,f4,f5,f6,f7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7=this,d8="div",d9=null,e0="span",e1="type",e2="slug",e3="ref",e4="button",e5="trellis-btn trellis-btn-sm",e6="size",e7="align",e8=u.f,e9="opacity:0.4;",f0="change",f1="click",f2=A.j(d8,d9,d9)
f2.style.cssText="border:1px solid rgba(0,0,0,0.35);border-radius:8px;padding:0.6rem 0.8rem;margin-bottom:0.9rem;background:rgba(0,0,0,0.05);"
s=f3.h(0,"id")
s=A.j(d8,d9,"Frame "+A.a(s==null?"":s))
s.style.cssText="font-size:0.8rem;font-weight:700;margin-bottom:0.45rem;"
f2.append(s)
r=new A.kt(d7)
q=new A.ku(f3)
p=A.j(d8,d9,d9)
p.style.cssText=u.p
s=A.j(e0,d9,e1)
s.style.cssText="font-size:0.78rem;opacity:0.65;width:34px;"
p.append(s)
s=v.G
o=s.document.createElement("select")
o.style.cssText=u.c
for(n=["doc","asset","text","shape"],m=0;m<4;++m){l=n[m]
k=s.document.createElement("option")
k.value=l
k.text=l
j=f3.h(0,e1)
k.selected=l===A.a(j==null?"doc":j)
o.append(k)}A.w(o,f0,new A.k7(r,f3,o),!1)
p.append(o)
f2.append(p)
n=f3.h(0,e1)
if(A.a(n==null?"doc":n)==="shape"){i=A.j(d8,d9,d9)
i.style.cssText=u.p
n=A.j(e0,d9,"shape")
n.style.cssText="font-size:0.78rem;opacity:0.65;width:44px;"
i.append(n)
h=s.document.createElement("select")
h.style.cssText=u.c
for(n=["rect","ellipse"],m=0;m<2;++m){g=n[m]
k=s.document.createElement("option")
k.value=g
k.text=g
j=f3.h(0,"shape")
k.selected=g===A.a(j==null?"rect":j)
h.append(k)}A.w(h,f0,new A.k8(r,f3,h),!1)
i.append(h)
f2.append(i)}n=f3.h(0,e1)
f=A.a(n==null?"doc":n)
n=f==="doc"
if(n){e=s.document.createElement("select")
e.style.cssText="padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;width:100%;margin-bottom:0.45rem;"
k=A.i(f4).i("aU<2>")
d=A.P(new A.aU(f4,k),k.i("d.E"))
B.b.dA(d,new A.k9())
for(k=d.length,c=!1,m=0;m<d.length;d.length===k||(0,A.D)(d),++m){b=d[m]
a=A.a(b.h(0,e2))
j=f3.h(0,e3)
if(a===A.a(j==null?"":j))c=!0
j=s.document.createElement("option")
j.value=a
a0=b.h(0,"title")
j.text=A.a(a0==null?a:a0)
e.append(j)}if(!c){k=f3.h(0,e3)
k=A.a(k==null?"":k).length!==0}else k=!1
if(k){k=s.document.createElement("option")
k.value=A.a(f3.h(0,e3))
k.text="\u26a0 "+A.a(f3.h(0,e3))+" (not in issue/docs)"
k.selected=!0
e.append(k)}if(J.B(e.options.length,0)){k=s.document.createElement("option")
k.value=""
k.text="(no documents available)"
e.append(k)}A.w(e,f0,new A.kk(r,f3,e),!1)
f2.append(e)}else if(f==="asset"){a1=A.j(d8,d9,d9)
a1.style.cssText=u.h
a2=A.j(e4,e5,"\ud83d\uddbc Library\u2026")
a2.style.cssText="font-size:0.75rem;flex-shrink:0;"
A.w(a2,f1,new A.km(f7,r,f3),!1)
a1.append(a2)
a3=s.document.createElement("input")
a3.type="text"
k=f3.h(0,e3)
a3.value=A.a(k==null?"":k)
a3.placeholder="\u2026or paste an asset URL"
a3.style.cssText="padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;flex:1;min-width:0;"
A.w(a3,f0,new A.kn(r,f3,a3),!1)
a1.append(a3)
f2.append(a1)}a4=A.j(d8,d9,d9)
a4.style.cssText="display:grid;grid-template-columns:repeat(4,1fr);gap:0.35rem;margin-bottom:0.45rem;"
for(k=["x","y","w","h"],m=0;m<4;++m){g=k[m]
a5=A.j("label",d9,d9)
a5.style.cssText="display:block;font-size:0.68rem;opacity:0.6;"
a5.append(s.document.createTextNode(g))
a6=s.document.createElement("input")
a6.type="number"
a6.step="0.5"
a6.value=A.a(q.$1(g))
a6.style.cssText="padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;width:100%;margin-top:0.1rem;"
A.w(a6,f0,new A.ko(r,a6,q,g,f3),!1)
a5.append(a6)
a4.append(a5)}f2.append(a4)
if(n){a7=A.j(d8,d9,d9)
a7.style.cssText=u.p
k=A.j(e0,d9,"columns")
k.style.cssText=u.V
a7.append(k)
a8=s.document.createElement("input")
a8.type="number"
a8.min="1"
a8.max="6"
a8.step="1"
k=A.O(f3.h(0,"columns"))
k=k==null?d9:B.c.am(k)
a8.value=""+(k==null?1:k)
a8.style.cssText="padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;width:64px;"
A.w(a8,f0,new A.kp(r,a8,f3),!1)
a7.append(a8)
f2.append(a7)
a9=A.j(d8,d9,d9)
a9.style.cssText=u.p
k=A.j(e0,d9,"blocks")
k.style.cssText=u.V
a9.append(k)
for(k=["from","to"],m=0;m<2;++m){g=k[m]
a6=s.document.createElement("input")
a6.type="number"
a6.min="0"
a6.step="1"
a6.placeholder=g
j=f3.h(0,g)==null?"":A.a(f3.h(0,g))
a6.value=j
a6.style.cssText="padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;width:56px;"
A.w(a6,f0,new A.kq(r,a6,f3,g),!1)
a9.append(a6)}k=A.j(e0,d9,"top-level blocks (blank = all) \u2014 split long articles across frames")
k.style.cssText="font-size:0.68rem;opacity:0.55;flex:1;"
a9.append(k)
f2.append(a9)
b0=A.j("label",d9,d9)
b0.style.cssText="display:flex;gap:0.45rem;align-items:center;font-size:0.78rem;opacity:0.75;margin-bottom:0.45rem;cursor:pointer;"
b1=s.document.createElement("input")
b1.type="checkbox"
b1.checked=J.B(f3.h(0,"headline"),!0)
A.w(b1,f0,new A.kr(r,b1,f3),!1)
b0.append(b1)
b0.append(A.j(e0,d9,"headline \u2014 print the document title above the body"))
f2.append(b0)}k=f==="text"
if(k||f==="shape"){b2=s.document.createElement("textarea")
j=f3.h(0,"text")
b2.value=A.a(j==null?"":j)
b2.rows=3
b2.style.cssText="width:100%;padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;font-size:0.82rem;resize:vertical;box-sizing:border-box;"
A.w(b2,f0,new A.ks(r,f3,b2),!1)
f2.append(b2)}b3=s.document.createElement("input")
b3.type="text"
j=f3.h(0,"caption")
b3.value=A.a(j==null?"":j)
b3.placeholder="caption (optional)"
b3.style.cssText="padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;width:100%;margin-top:0.4rem;box-sizing:border-box;"
A.w(b3,f0,new A.ka(r,f3,b3),!1)
f2.append(b3)
b4=new A.kv()
b5=new A.k4(f3,r)
j=A.j(d8,d9,"style")
j.style.cssText="font-size:0.72rem;font-weight:700;opacity:0.6;margin:0.3rem 0 0.35rem;"
f2.append(j)
b6=s.document.createElement("input")
b5.$3(b6,"bg","#hex / color / blank = default")
f2.append(b4.$2("bg",b6))
if(f!=="asset"){b7=s.document.createElement("input")
b5.$3(b7,"color","#hex / color / blank = ink")
f2.append(b4.$2("color",b7))
b8=s.document.createElement("input")
b5.$3(b8,"font","font-family \u2014 e.g. Georgia, serif (blank = theme)")
b8.setAttribute("list","fp-font-suggestions")
f2.append(b4.$2("font",b8))
b9=s.document.createElement("datalist")
b9.id="fp-font-suggestions"
for(m=0;m<11;++m){c0=B.bl[m]
j=s.document.createElement("option")
j.value=c0
b9.append(j)}f2.append(b9)
c1=s.document.createElement("input")
c1.type="number"
c1.min="4"
c1.max="200"
c1.step="1"
n=n?"auto-fit":"px"
c1.placeholder=n
n=f3.h(0,e6)==null?"":A.a(f3.h(0,e6))
c1.value=n
c1.style.cssText=u.c
A.w(c1,f0,new A.kb(r,c1,f3),!1)
f2.append(b4.$2(e6,c1))
if(k){c2=s.document.createElement("select")
new A.k1(f3,r).$4(c2,e7,B.bn,"default align")
f2.append(b4.$2(e7,c2))}}if(d7.x==null)d7.bL().af(new A.kc(d7),t.H)
c3=A.j(d8,d9,d9)
c3.style.cssText="display:flex;gap:0.35rem;align-items:center;margin:0.45rem 0 0.6rem;"
c4=s.document.createElement("select")
c4.style.cssText="padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;flex:1;min-width:0;font-size:0.78rem;"
n=s.document.createElement("option")
n.value=""
n.text="Brand kit\u2026"
c4.append(n)
n=d7.x
if(n==null)n=B.p
k=n.length
m=0
for(;m<n.length;n.length===k||(0,A.D)(n),++m){g=n[m]
j=s.document.createElement("option")
j.value=A.a(g.h(0,e2))
a0=g.h(0,"name")
j.text=A.a(a0==null?g.h(0,e2):a0)
c4.append(j)}c3.append(c4)
c5=A.j(e4,e5,"Apply")
c5.style.cssText="font-size:0.72rem;flex-shrink:0;"
A.w(c5,f1,new A.kd(d7,c4,r,f3),!1)
c3.append(c5)
c6=A.j(e4,e5,"Save as kit")
c6.style.cssText="font-size:0.72rem;flex-shrink:0;"
c6.title="Store this frame's style as a reusable brand kit"
A.w(c6,f1,new A.ke(d7,f3),!1)
c3.append(c6)
f2.append(c3)
c7=A.j(d8,d9,d9)
c7.style.cssText=u.h
for(s=[B.bZ,B.cd],m=0;m<2;++m){n={}
k=s[m]
n.a=null
n.a=k.b
c8=A.j(e4,e5,k.a)
c8.style.cssText="font-size:0.72rem;"
A.w(c8,f1,new A.kf(n,r,f5,f3),!1)
c7.append(c8)}f2.append(c7)
c9=d7.cR(f5).length
if(c9>0){d0=A.j(d8,d9,d9)
d0.style.cssText="display:flex;flex-wrap:wrap;gap:0.3rem;margin:0.5rem 0 0.4rem;align-items:center;"
s=A.j(e0,d9,c9>1?"align "+c9:e7)
s.style.cssText=u.w
d0.append(s)
for(s=[B.ai,B.c1,B.aj,B.cc,B.ca,B.c6],m=0;m<6;++m){n={}
k=s[m]
n.a=null
n.a=k.b
c8=A.j(e4,e5,k.a)
c8.style.cssText=u.f
A.w(c8,f1,new A.kg(n,d7,r,f5),!1)
d0.append(c8)}f2.append(d0)
d1=A.j(d8,d9,d9)
d1.style.cssText=u.m
s=A.j(e0,d9,"distribute")
s.style.cssText=u.w
d1.append(s)
for(s=[B.c_,B.c0],n=c9<3,m=0;m<2;++m){k={}
j=s[m]
k.a=null
k.a=j.b
c8=A.j(e4,e5,j.a)
j=c8.style
j.cssText=e8+(n?e9:"")
c8.disabled=n
A.w(c8,f1,new A.kh(k,d7,r,f5),!1)
d1.append(c8)}f2.append(d1)}d2=A.j(d8,d9,d9)
d2.style.cssText=u.m
s=A.j(e0,d9,"group")
s.style.cssText=u.w
d2.append(s)
d3=A.j(e4,e5,c9>1?"Group "+c9+" selected":"Group")
s=d3.style
n=c9<2
s.cssText=e8+(n?e9:"")
d3.disabled=n
d3.title="Frames in a group drag together (same page only)"
A.w(d3,f1,new A.ki(d7,r,f5),!1)
d2.append(d3)
s=f3.h(0,"group")
d4=A.a(s==null?"":s)
if(d4.length!==0){d5=A.j(e4,e5,"Ungroup")
d5.style.cssText=u.f
A.w(d5,f1,new A.kj(r,f5,d4),!1)
d2.append(d5)
s=A.j(e0,d9,"moves together")
s.style.cssText="font-size:0.68rem;opacity:0.5;"
d2.append(s)}f2.append(d2)
d6=A.j(e4,e5,"Delete frame")
d6.style.cssText="font-size:0.75rem;color:crimson;margin-top:0.5rem;"
A.w(d6,f1,new A.kl(d7,r,f5,f3),!1)
f2.append(d6)
return f2},
cR(a){var s,r=this.y
if(r<0||r>=a.length)return B.p
r=t.g.a(a[r].h(0,"frames"))
if(r==null)r=B.f
r=J.al(r,t.f)
r=A.ad(r,new A.l_(),r.$ti.i("d.E"),t.P)
s=A.P(r,A.i(r).i("d.E"))
r=A.ai(s).i("bx<1>")
r=A.P(new A.bx(s,new A.l0(this,s),r),r.i("d.E"))
return r},
dI(a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a="x",a0="y",a1=this.cR(a4),a2=a1.length
if(a2===0)return
if(B.a.F(a3,"dist")&&a2<3){this.d.$1("Distribute needs 3+ selected frames on one page.")
return}s=new A.jy()
r=a3==="distX"
if(r||a3==="distY"){q=A.e(a1.slice(0),A.ai(a1))
B.b.dA(q,new A.jo(s,r))
p=r?a:a0
o=r?"w":"h"
n=s.$2(B.b.gY(q),p)
a2=s.$2(B.b.gaH(q),p)
r=s.$2(B.b.gaH(q),o)
m=B.b.f3(q,0,new A.jp(s,o))
l=q.length
k=(a2+r-n-m)/(l-1)
for(j=n,i=0;i<q.length;q.length===l||(0,A.D)(q),++i){h=q[i]
h.j(0,p,j)
j+=s.$2(h,o)+k}}else{if(a2===1){g=0
f=0
e=100
d=100}else{a2=A.ai(a1).i("a1<1,l>")
g=new A.a1(a1,new A.jq(s),a2).ca(0,new A.jr())
f=new A.a1(a1,new A.js(s),a2).ca(0,new A.jt())
e=new A.a1(a1,new A.ju(s),a2).ca(0,new A.jv())-g
d=new A.a1(a1,new A.jw(s),a2).ca(0,new A.jx())-f}for(a2=a1.length,r=f+d,l=g+e,i=0;i<a1.length;a1.length===a2||(0,A.D)(a1),++i){h=a1[i]
c=s.$2(h,"w")
b=s.$2(h,"h")
switch(a3){case"left":h.j(0,a,g)
break
case"centerX":h.j(0,a,g+(e-c)/2)
break
case"right":h.j(0,a,l-c)
break
case"top":h.j(0,a0,f)
break
case"middleY":h.j(0,a0,f+(d-b)/2)
break
case"bottom":h.j(0,a0,r-b)
break}h.j(0,a,B.c.T(A.ba(h.h(0,a)),0,100-c))
h.j(0,a0,B.c.T(A.ba(h.h(0,a0)),0,100-b))}}this.G()},
hZ(a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=null,a=t.g.a(a0.h(0,"frames"))
if(a==null)a=B.f
s=A.j("div",b,b)
s.style.cssText=u.N+A.a(A.qi(a2))+u.D
r=A.j("div",b,b)
r.style.cssText="position:absolute;top:2px;left:8px;right:60px;font-size:0.65rem;opacity:0.45;display:flex;align-items:center;gap:0.4rem;"
q=A.j("span",b,"page "+(a3+1))
q.style.cssText="font-weight:700;"
r.append(q)
for(q=[B.cb,B.c5],p=0;p<2;++p){o={}
n=q[p]
o.a=null
o.a=n.b
m=A.j("button",b,n.a)
m.style.cssText="background:none;border:none;cursor:pointer;font-size:0.7rem;opacity:0.6;padding:0 2px;"
A.w(m,"click",new A.ky(o,c,a3,a4),!1)
r.append(m)}l=A.j("button",b,"\u2715")
l.style.cssText="margin-left:auto;background:none;border:none;cursor:pointer;font-size:0.7rem;opacity:0.5;color:crimson;"
A.w(l,"click",new A.kz(c,a4,a0),!1)
r.append(l)
s.append(r)
for(q=J.ap(a),o=t.f,n=t.P,k=c.Q,j=t.N,i=t.z,h=0;h<q.gk(a);++h){g=q.h(a,h)
if(!o.b(g))continue
f=g.v(0,j,i)
e=A.qg(f,a1)
e.setAttribute("data-frame-id",A.a(f.h(0,"id")))
if(a3===c.y&&h===c.z){e.style.outline="2px solid #2b6cb0"
e.style.outlineOffset="-1px"}else if(k.E(0,A.a(f.h(0,"id")))){e.style.outline="1px dashed #2b6cb0"
e.style.outlineOffset="-1px"}d=q.bx(a,o)
d=A.ad(d,new A.kA(),d.$ti.i("d.E"),n)
d=A.P(d,A.i(d).i("d.E"))
c.it(e,f,s,a3,h,a5,d)
s.append(e)}return s},
it(a,b,c,d,e,f,g){var s,r
a.style.cursor="move"
a.style.userSelect="none"
s=A.j("div",null,null)
s.style.cssText="position:absolute;right:0;bottom:0;width:12px;height:12px;cursor:nwse-resize;background:rgba(43,108,176,0.55);border-radius:2px 0 3px 0;"
a.append(s)
r=new A.kR(this,c,b,g,a,d,e)
a.addEventListener("mousedown",A.a0(new A.kP(r)))
s.addEventListener("mousedown",A.a0(new A.kQ(r)))}}
A.jA.prototype={
$1(a){var s,r,q,p,o,n=this.a
if(!n.f||n.r==null)return
s=a.target
if(s!=null)if(A.aq(s,"HTMLElement")){r=A.aq(s,"HTMLInputElement")
q=!0
if(!r){r=A.aq(s,"HTMLTextAreaElement")
if(!r){r=A.aq(s,"HTMLSelectElement")
if(!r)r=s.closest('[contenteditable="true"]')!=null
else r=q}else r=q}else r=q
q=r}else q=!1
else q=!1
if(!q){p=a.shiftKey?0.1:0.5
switch(a.key){case"ArrowLeft":a.preventDefault()
n.bN(-p,0)
return
case"ArrowRight":a.preventDefault()
n.bN(p,0)
return
case"ArrowUp":a.preventDefault()
n.bN(0,-p)
return
case"ArrowDown":a.preventDefault()
n.bN(0,p)
return}}if(!(a.ctrlKey||a.metaKey))return
o=a.key.toLowerCase()
r=o==="z"
if(r&&a.shiftKey){a.preventDefault()
n.cP()}else if(r){a.preventDefault()
n.eF()}else if(o==="y"){a.preventDefault()
n.cP()}else if(o==="="||o==="+"){a.preventDefault()
n.b0(n.CW+0.1)}else if(o==="-"||o==="_"){a.preventDefault()
n.b0(n.CW-0.1)}},
$S:2}
A.jB.prototype={
$1(a){var s,r=this.a
if(r.f)s=!(a.ctrlKey||a.metaKey)
else s=!0
if(s)return
a.preventDefault()
s=r.CW
r.b0(s+(a.deltaY<0?0.1:-0.1))},
$S:2}
A.kY.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.kZ.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.jz.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.kO.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.kN.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.lr.prototype={
$0(){var s=J.al(this.a,t.f)
s=A.ad(s,new A.ls(),s.$ti.i("d.E"),t.P)
s=A.P(s,A.i(s).i("d.E"))
return s},
$S:37}
A.ls.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.lq.prototype={
$0(){var s,r,q=this.b.$0(),p=this.a,o=p.y
if(o<0||o>=J.W(q)||p.z<0)return null
s=t.g.a(J.b1(q,o).h(0,"frames"))
if(s==null)s=B.f
o=J.ap(s)
if(p.z>=o.gk(s))return null
r=o.h(s,p.z)
return t.f.b(r)?r.v(0,t.N,t.z):null},
$S:90}
A.l9.prototype={
$1(a){var s,r,q,p,o,n=null,m="sheet",l=this.b.value,k=this.c
if(l==="custom"){k.j(0,"size","custom")
s=t.T.a(k.h(0,m))
r=s==null?n:s.v(0,t.N,t.z)
s=r==null
q=A.O(s?n:r.h(0,"w"))
if(q==null)q=n
if(q==null)q=8.5
p=A.O(s?n:r.h(0,"h"))
if(p==null)p=n
if(p==null)p=11
s=s?n:r.h(0,"unit")
k.j(0,m,A.ab(["w",q,"h",p,"unit",A.a(s==null?"in":s),"label","Custom"],t.N,t.K))}else{k.j(0,"size",l)
o=B.C.h(0,l)
k.j(0,m,A.ab(["w",o.h(0,"w"),"h",o.h(0,"h"),"unit",o.h(0,"unit"),"label",o.h(0,"label")],t.N,t.z))}this.a.G()},
$S:0}
A.la.prototype={
$1(a){var s,r,q,p=this,o=p.c,n=t.T.a(o.h(0,"sheet"))
if(n==null){n=t.z
n=A.y(n,n)}s=n.v(0,t.N,t.z)
n=p.a
r=n.b
q=A.n_(p.d.value)
if(q==null){q=A.O(p.e.h(0,n.b))
if(q==null)q=null}s.j(0,r,q==null?n.a:q)
n=s.h(0,"unit")
s.j(0,"unit",A.a(n==null?"in":n))
s.j(0,"label","Custom")
o.j(0,"sheet",s)
o.j(0,"size","custom")
p.b.G()},
$S:0}
A.lb.prototype={
$1(a){var s,r=this.b,q=t.T.a(r.h(0,"sheet"))
if(q==null){q=t.z
q=A.y(q,q)}s=q.v(0,t.N,t.z)
s.j(0,"unit",this.c.value)
s.j(0,"label","Custom")
r.j(0,"sheet",s)
r.j(0,"size","custom")
this.a.G()},
$S:0}
A.li.prototype={
$1(a){var s,r,q,p,o,n,m,l=this,k=l.b.$0()
if(J.W(k)===0){k=A.e([A.ab(["id","p1","frames",[]],t.N,t.z)],t.Y)
l.c.j(0,"pages",k)}s=J.aJ(k)
r=s.gaH(k)
q=t.g.a(r.h(0,"frames"))
if(q==null)q=[]
q=J.al(q,t.f)
q=A.ad(q,new A.l8(),q.$ti.i("d.E"),t.P)
p=A.P(q,A.i(q).i("d.E"))
q=A.y(t.N,t.z)
q.j(0,"id","f"+Date.now())
o=l.d
q.j(0,"type",o)
q.j(0,"x",10)
q.j(0,"y",10)
n=o==="doc"
if(n)m=40
else m=o==="shape"?22:35
q.j(0,"w",m)
if(n)n=60
else n=o==="shape"?22:30
q.j(0,"h",n)
if(o==="text")q.j(0,"text","Text")
if(o==="shape")q.j(0,"shape","rect")
p.push(q)
r.j(0,"frames",p)
q=l.a
q.y=s.gk(k)-1
q.z=p.length-1
q.G()},
$S:0}
A.l8.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.lj.prototype={
$1(a){var s=this,r=s.a,q=r.ht(s.b.$0(),s.c,s.d),p=r.d
if(q===0)p.$1("Nothing to place \u2014 all issue documents are already framed.")
else p.$1("Placed "+q+" document(s) \u2014 Save flatplan to keep.")
r.G()},
$S:0}
A.lk.prototype={
$1(a){return this.a.G()},
$S:40}
A.ll.prototype={
$1(a){var s,r,q,p,o,n,m,l=this,k=l.b.value
if(k.length===0)return
s=l.a
r=s.w
if(r==null)r=B.p
q=B.b.d7(r,new A.l6(k),new A.l7()).h(0,"flatplan")
r=t.f
if(r.b(q)){p=r.a(B.e.U(B.e.a3(q,null),null)).v(0,t.N,t.z)
r=l.c
r.q(0)
r.P(0,p)
o=t.g.a(p.h(0,"pages"))
if(o==null)o=[]
n=l.d
m=J.aJ(n)
m.q(n)
m.P(n,o)
r.j(0,"pages",n)
s.z=s.y=-1
s.d.$1("Template applied \u2014 Save flatplan to keep.")}s.G()},
$S:0}
A.l6.prototype={
$1(a){return A.a(a.h(0,"slug"))===this.a},
$S:6}
A.l7.prototype={
$0(){return B.B},
$S:24}
A.lm.prototype={
$1(a){var s,r=v.G.window.prompt("Template name","Untitled template")
if(r==null||B.a.an(r).length===0)return
s=this.a
s.az(new A.l5(s,r,this.b))},
$S:0}
A.l5.prototype={
$0(){var s=0,r=A.r(t.H),q=this,p
var $async$$0=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:p=q.a
s=2
return A.k(p.a.bv("/pencraft/flatplan-templates",A.ab(["name",B.a.an(q.b),"flatplan",q.c],t.N,t.z)),$async$$0)
case 2:p.w=null
p.d.$1("Template saved.")
p.G()
return A.p(null,r)}})
return A.q($async$$0,r)},
$S:5}
A.ln.prototype={
$1(a){var s,r,q,p=this.b.value
if(p.length===0){this.a.d.$1("Pick a template in the dropdown first.")
return}s=this.a
r=s.w
if(r==null)r=B.p
r=B.b.d7(r,new A.l2(p),new A.l3()).h(0,"name")
q=A.a(r==null?p:r)
if(!v.G.window.confirm('Delete template "'+q+'"?'))return
s.az(new A.l4(s,p))},
$S:0}
A.l2.prototype={
$1(a){return A.a(a.h(0,"slug"))===this.a},
$S:6}
A.l3.prototype={
$0(){return B.B},
$S:24}
A.l4.prototype={
$0(){var s=0,r=A.r(t.H),q=this,p
var $async$$0=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:p=q.a
s=2
return A.k(p.a.bY("/pencraft/flatplan-templates/"+q.b),$async$$0)
case 2:p.w=null
p.d.$1("Template deleted.")
p.G()
return A.p(null,r)}})
return A.q($async$$0,r)},
$S:5}
A.lo.prototype={
$1(a){var s=this.b.$0()
J.cv(s,A.ab(["id","p"+Date.now(),"frames",[]],t.N,t.z))
this.c.j(0,"pages",s)
this.a.G()},
$S:0}
A.lp.prototype={
$1(a){return this.a.a.$0()},
$S:0}
A.lc.prototype={
$1(a){var s=this.a
return s.b0(s.CW-0.1)},
$S:0}
A.ld.prototype={
$1(a){var s=this.a
return s.b0(s.CW+0.1)},
$S:0}
A.le.prototype={
$1(a){return this.a.b0(1)},
$S:0}
A.lf.prototype={
$1(a){var s=this.a
return s.az(new A.l1(s,this.b,this.c))},
$S:0}
A.l1.prototype={
$0(){var s=0,r=A.r(t.H),q=this,p
var $async$$0=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:p=q.a
s=2
return A.k(p.a.c8("/pencraft/issues/"+q.b+"/flatplan",q.c.v(0,t.N,t.z)),$async$$0)
case 2:p.B()
s=3
return A.k(p.e.$0(),$async$$0)
case 3:p.d.$1("Flatplan saved.")
p.G()
return A.p(null,r)}})
return A.q($async$$0,r)},
$S:5}
A.lg.prototype={
$1(a){var s=this.a
s.B()
s.G()},
$S:0}
A.lh.prototype={
$0(){return A.fe(this.a)},
$S:5}
A.kK.prototype={
$1(a){var s
A:{if("doc"===a){s="\xb6"
break A}if("asset"===a){s="\u25a3"
break A}if("text"===a){s="T"
break A}if("shape"===a){s="\u25c6"
break A}s="\xb7"
break A}return s},
$S:13}
A.kF.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.kL.prototype={
$2(a,b){var s=A.j("button",null,a)
s.style.cssText="border:none;background:transparent;cursor:pointer;font-size:0.62rem;padding:0 0.12rem;opacity:0.55;line-height:1;"
A.w(s,"click",new A.kM(b),!1)
this.a.append(s)},
$S:93}
A.kM.prototype={
$1(a){a.stopPropagation()
this.a.$0()},
$S:0}
A.kG.prototype={
$0(){var s,r,q,p,o=this
if(o.b>=o.c.length-1)return
s=o.d
r=o.e
q=J.hR(t.j.a(s[r].h(0,"frames")))
p=B.b.dc(q,new A.kE(o.f))
if(p<0||p>=q.length-1)return
B.b.dd(q,p+1,B.b.b7(q,p))
s[r].j(0,"frames",q)
o.a.G()},
$S:1}
A.kE.prototype={
$1(a){return t.f.b(a)&&A.a(a.h(0,"id"))===A.a(this.a.h(0,"id"))},
$S:15}
A.kH.prototype={
$0(){var s,r,q,p,o=this
if(o.b<=0)return
s=o.c
r=o.d
q=J.hR(t.j.a(s[r].h(0,"frames")))
p=B.b.dc(q,new A.kD(o.e))
if(p<=0)return
B.b.dd(q,p-1,B.b.b7(q,p))
s[r].j(0,"frames",q)
o.a.G()},
$S:1}
A.kD.prototype={
$1(a){return t.f.b(a)&&A.a(a.h(0,"id"))===A.a(this.a.h(0,"id"))},
$S:15}
A.kI.prototype={
$0(){var s,r,q,p,o,n,m=this
if(!v.G.window.confirm("Delete this frame?"))return
s=m.b
r=m.c
q=J.al(t.j.a(s[r].h(0,"frames")),t.f)
q=A.ad(q,new A.kB(),q.$ti.i("d.E"),t.P)
p=m.d
o=A.i(q).i("bx<d.E>")
n=A.P(new A.bx(q,new A.kC(p),o),o.i("d.E"))
q=m.a
q.Q.t(0,A.a(p.h(0,"id")))
s[r].j(0,"frames",n)
if(q.y===r){s=q.z
r=m.e
if(s===r)q.z=-1
else if(s>r)q.z=s-1}q.G()},
$S:1}
A.kB.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.kC.prototype={
$1(a){return A.a(a.h(0,"id"))!==A.a(this.a.h(0,"id"))},
$S:6}
A.kJ.prototype={
$1(a){var s=this.a
s.y=this.b
s.z=this.c
s.G()},
$S:0}
A.kt.prototype={
$1(a){a.$0()
this.a.G()},
$S:12}
A.ku.prototype={
$1(a){var s=this.a.h(0,a)
return typeof s=="number"?s:0},
$S:39}
A.k7.prototype={
$1(a){return this.a.$1(new A.jU(this.b,this.c))},
$S:0}
A.jU.prototype={
$0(){var s=this.a,r=this.b
s.j(0,"type",r.value)
if(!B.b.E(A.e(["text","shape"],t.s),r.value)&&s.h(0,"ref")==null)s.j(0,"ref","")},
$S:1}
A.k8.prototype={
$1(a){return this.a.$1(new A.jS(this.b,this.c))},
$S:0}
A.jS.prototype={
$0(){var s=this.b.value
this.a.j(0,"shape",s)
return s},
$S:1}
A.k9.prototype={
$2(a,b){return B.a.a7(A.a(a.h(0,"title")),A.a(b.h(0,"title")))},
$S:41}
A.kk.prototype={
$1(a){return this.a.$1(new A.jR(this.b,this.c))},
$S:0}
A.jR.prototype={
$0(){var s=this.b.value
this.a.j(0,"ref",s)
return s},
$S:1}
A.km.prototype={
$1(a){A.mG("image",new A.jQ(this.b,this.c),this.a)},
$S:0}
A.jQ.prototype={
$1(a){return this.a.$1(new A.jF(this.b,a))},
$S:32}
A.jF.prototype={
$0(){var s=this.b
this.a.j(0,"ref",s)
return s},
$S:1}
A.kn.prototype={
$1(a){return this.a.$1(new A.jP(this.b,this.c))},
$S:0}
A.jP.prototype={
$0(){var s=J.hS(this.b.value)
this.a.j(0,"ref",s)
return s},
$S:1}
A.ko.prototype={
$1(a){var s=this
return s.a.$1(new A.jO(s.b,s.c,s.d,s.e))},
$S:0}
A.jO.prototype={
$0(){var s,r,q=this,p=A.n_(q.a.value)
if(p==null)p=q.b.$1(q.c)
s=q.d
r=q.c
s.j(0,r,B.c.T(p,0,100))
if(r==="w"||r==="h")s.j(0,r,B.c.T(A.ba(s.h(0,r)),1,100))},
$S:1}
A.kp.prototype={
$1(a){return this.a.$1(new A.jN(this.b,this.c))},
$S:0}
A.jN.prototype={
$0(){var s=A.cf(this.a.value,null)
this.b.j(0,"columns",B.d.T(s==null?1:s,1,6))},
$S:1}
A.kq.prototype={
$1(a){var s=this
s.a.$1(new A.jM(s.b,s.c,s.d))},
$S:0}
A.jM.prototype={
$0(){var s,r,q=this.a,p=A.cf(q.value,null)
q=p==null||J.hS(q.value).length===0
s=this.b
r=this.c
if(q)s.t(0,r)
else s.j(0,r,B.d.T(p,0,9999))},
$S:1}
A.kr.prototype={
$1(a){return this.a.$1(new A.jL(this.b,this.c))},
$S:0}
A.jL.prototype={
$0(){var s="headline",r=this.b
if(this.a.checked)r.j(0,s,!0)
else r.t(0,s)},
$S:1}
A.ks.prototype={
$1(a){return this.a.$1(new A.jK(this.b,this.c))},
$S:0}
A.jK.prototype={
$0(){var s=this.b.value
this.a.j(0,"text",s)
return s},
$S:1}
A.ka.prototype={
$1(a){return this.a.$1(new A.jJ(this.b,this.c))},
$S:0}
A.jJ.prototype={
$0(){var s=this.b.value
this.a.j(0,"caption",s)
return s},
$S:1}
A.kv.prototype={
$2(a,b){var s,r=A.j("div",null,null)
r.style.cssText="display:flex;gap:0.5rem;align-items:center;margin-bottom:0.4rem;"
s=A.j("span",null,a)
s.style.cssText="font-size:0.78rem;opacity:0.65;width:44px;flex-shrink:0;"
r.append(s)
b.style.flex="1"
b.style.minWidth="0"
r.append(b)
return r},
$S:97}
A.k4.prototype={
$3(a,b,c){var s,r
a.type="text"
s=this.a
r=s.h(0,b)
a.value=A.a(r==null?"":r)
a.placeholder=c
a.style.cssText=u.c
A.w(a,"change",new A.k6(this.b,a,s,b),!1)},
$S:98}
A.k6.prototype={
$1(a){var s=this
return s.a.$1(new A.k5(s.b,s.c,s.d))},
$S:0}
A.k5.prototype={
$0(){var s=J.hS(this.a.value),r=this.b,q=this.c
if(s.length===0)r.t(0,q)
else r.j(0,q,s)},
$S:1}
A.k1.prototype={
$4(a,b,c,d){var s,r,q,p,o,n,m,l,k
a.style.cssText=u.c
s=v.G
r=s.document.createElement("option")
r.value=""
r.text=d
q=this.a
p=q.h(0,b)
r.selected=A.a(p==null?"":p).length===0
a.append(r)
r=q.h(0,b)
o=A.a(r==null?"":r)
n=o.length===0
for(m=0;m<4;++m){r=c[m]
l=r.a
p=l===o
if(p)n=!0
k=s.document.createElement("option")
k.value=l
k.text=r.b
k.selected=p
a.append(k)}if(!n){s=s.document.createElement("option")
s.value=o
s.text=o
s.selected=!0
a.append(s)}A.w(a,"change",new A.k3(this.b,a,q,b),!1)},
$S:99}
A.k3.prototype={
$1(a){var s=this
return s.a.$1(new A.k2(s.b,s.c,s.d))},
$S:0}
A.k2.prototype={
$0(){var s=this.a,r=this.b,q=this.c
if(J.W(s.value)===0)r.t(0,q)
else r.j(0,q,s.value)},
$S:1}
A.kb.prototype={
$1(a){return this.a.$1(new A.k0(this.b,this.c))},
$S:0}
A.k0.prototype={
$0(){var s,r=this.a,q=A.n_(r.value)
r=q==null||J.hS(r.value).length===0
s=this.b
if(r)s.t(0,"size")
else s.j(0,"size",B.c.T(q,4,200))},
$S:1}
A.kc.prototype={
$1(a){return this.a.G()},
$S:40}
A.kd.prototype={
$1(a){var s,r,q,p=this,o=p.b.value
if(o.length===0){p.a.d.$1("Pick a brand kit first.")
return}s=p.a
r=s.x
if(r==null)r=B.p
q=B.b.d7(r,new A.jY(o),new A.jZ()).h(0,"style")
if(t.f.b(q)){p.c.$1(new A.k_(q,p.d))
s.d.$1("Brand kit applied.")}},
$S:0}
A.jY.prototype={
$1(a){return A.a(a.h(0,"slug"))===this.a},
$S:6}
A.jZ.prototype={
$0(){return B.B},
$S:24}
A.k_.prototype={
$0(){var s,r,q,p,o
for(s=this.a.ga9(),s=s.gu(s),r=this.b;s.m();){q=s.gn()
p=q.b
o=B.a.an(A.a(p==null?"":p))
q=q.a
if(o.length===0)r.t(0,q)
else r.j(0,q,p)}},
$S:1}
A.ke.prototype={
$1(a){var s,r,q,p,o,n=v.G.window.prompt("Brand kit name","Untitled kit")
if(n==null||B.a.an(n).length===0)return
s=A.y(t.N,t.z)
for(r=["color","bg","font","size","align"],q=this.b,p=0;p<5;++p){o=r[p]
if(q.h(0,o)!=null)s.j(0,o,q.h(0,o))}r=this.a
r.az(new A.jX(r,n,s))},
$S:0}
A.jX.prototype={
$0(){var s=0,r=A.r(t.H),q=this,p
var $async$$0=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:p=q.a
s=2
return A.k(p.a.bv("/pencraft/brand-kits",A.ab(["name",B.a.an(q.b),"style",q.c],t.N,t.z)),$async$$0)
case 2:p.x=null
p.d.$1("Brand kit saved.")
p.G()
return A.p(null,r)}})
return A.q($async$$0,r)},
$S:5}
A.kf.prototype={
$1(a){var s=this
return s.b.$1(new A.jW(s.a,s.c,s.d))},
$S:0}
A.jW.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j
for(s=this.b,r=s.length,q=this.c,p=t.g,o=0;o<s.length;s.length===r||(0,A.D)(s),++o){n=s[o]
m=p.a(n.h(0,"frames"))
l=J.hR(m==null?B.f:m)
k=B.b.dc(l,new A.jE(q))
if(k<0)continue
j=k+this.a.a
if(j<0||j>=l.length)return
B.b.dd(l,j,B.b.b7(l,k))
n.j(0,"frames",l)
return}},
$S:1}
A.jE.prototype={
$1(a){return t.f.b(a)&&A.a(a.h(0,"id"))===A.a(this.a.h(0,"id"))},
$S:15}
A.kg.prototype={
$1(a){var s=this
return s.c.$1(new A.jV(s.a,s.b,s.d))},
$S:0}
A.jV.prototype={
$0(){return this.b.dI(this.a.a,this.c)},
$S:1}
A.kh.prototype={
$1(a){var s=this
return s.c.$1(new A.jT(s.a,s.b,s.d))},
$S:0}
A.jT.prototype={
$0(){return this.b.dI(this.a.a,this.c)},
$S:1}
A.ki.prototype={
$1(a){return this.b.$1(new A.jI(this.a,this.c))},
$S:0}
A.jI.prototype={
$0(){var s,r,q,p="g"+Date.now()
for(s=this.a.cR(this.b),r=s.length,q=0;q<s.length;s.length===r||(0,A.D)(s),++q)s[q].j(0,"group",p)},
$S:1}
A.kj.prototype={
$1(a){return this.a.$1(new A.jH(this.b,this.c))},
$S:0}
A.jH.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j,i
for(s=this.a,r=s.length,q=this.b,p=t.f,o=t.P,n=t.g,m=0;m<s.length;s.length===r||(0,A.D)(s),++m){l=n.a(s[m].h(0,"frames"))
l=J.al(l==null?B.f:l,p)
k=A.ad(l,new A.jD(),l.$ti.i("d.E"),o)
for(l=A.i(k),j=new A.bH(J.T(k.a),k.b,l.i("bH<1,2>")),l=l.y[1];j.m();){i=j.a
if(i==null)i=l.a(i)
if(A.a(i.h(0,"group"))===q)i.t(0,"group")}}},
$S:1}
A.jD.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.kl.prototype={
$1(a){var s=this
return s.b.$1(new A.jG(s.a,s.c,s.d))},
$S:0}
A.jG.prototype={
$0(){var s,r,q,p,o,n,m,l
for(s=this.b,r=s.length,q=this.c,p=t.g,o=0;o<s.length;s.length===r||(0,A.D)(s),++o){n=s[o]
m=p.a(n.h(0,"frames"))
l=J.hR(m==null?B.f:m)
l.$flags&1&&A.Z(l,16)
B.b.eq(l,new A.jC(q),!0)
n.j(0,"frames",l)}s=this.a
s.Q.t(0,A.a(q.h(0,"id")))
s.z=s.y=-1},
$S:1}
A.jC.prototype={
$1(a){return t.f.b(a)&&A.a(a.h(0,"id"))===A.a(this.a.h(0,"id"))},
$S:15}
A.l_.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.l0.prototype={
$1(a){var s=this.a
return s.Q.E(0,A.a(a.h(0,"id")))||B.b.bq(this.b,a)===s.z},
$S:6}
A.jy.prototype={
$2(a,b){var s=a.h(0,b)
return typeof s=="number"?s:0},
$S:100}
A.jo.prototype={
$2(a,b){var s=this.a,r=this.b,q=s.$2(a,r?"x":"y")
return J.rv(q,s.$2(b,r?"x":"y"))},
$S:41}
A.jp.prototype={
$2(a,b){return a+this.a.$2(b,this.b)},
$S:101}
A.jq.prototype={
$1(a){return this.a.$2(a,"x")},
$S:16}
A.jr.prototype={
$2(a,b){return a<b?a:b},
$S:17}
A.js.prototype={
$1(a){return this.a.$2(a,"y")},
$S:16}
A.jt.prototype={
$2(a,b){return a<b?a:b},
$S:17}
A.ju.prototype={
$1(a){var s=this.a
return s.$2(a,"x")+s.$2(a,"w")},
$S:16}
A.jv.prototype={
$2(a,b){return a>b?a:b},
$S:17}
A.jw.prototype={
$1(a){var s=this.a
return s.$2(a,"y")+s.$2(a,"h")},
$S:16}
A.jx.prototype={
$2(a,b){return a>b?a:b},
$S:17}
A.ky.prototype={
$1(a){var s,r,q=this,p=q.c,o=p+q.a.a
if(o<0||o>=q.d.length)return
s=q.d
r=s[p]
s[p]=s[o]
s[o]=r
p=q.b
p.r.j(0,"pages",s)
p.y=o
p.G()},
$S:0}
A.kz.prototype={
$1(a){var s=this.a
return s.az(new A.kx(s,this.b,this.c))},
$S:0}
A.kx.prototype={
$0(){var s=0,r=A.r(t.H),q=this,p,o,n
var $async$$0=A.t(function(a,b){if(a===1)return A.o(b,r)
for(;;)switch(s){case 0:n=q.b
B.b.dl(n,new A.kw(q.c))
p=q.a
p.r.j(0,"pages",n)
o=p.y
n=n.length
if(o>=n){p.y=n-1
p.z=-1}p.G()
return A.p(null,r)}})
return A.q($async$$0,r)},
$S:5}
A.kw.prototype={
$1(a){return J.B(a.h(0,"id"),this.a.h(0,"id"))},
$S:6}
A.kA.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.kR.prototype={
$2(a7,a8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this,a5=null,a6={}
if(!J.B(a7.button,0))return
a7.preventDefault()
s=a4.a;++s.cx
r=a7.clientX
q=a7.clientY
p=a4.b
o=p.getBoundingClientRect()
n=a4.c
m=A.O(n.h(0,"x"))
l=m==null?a5:m
if(l==null)l=0
m=A.O(n.h(0,"y"))
k=m==null?a5:m
if(k==null)k=0
m=A.O(n.h(0,"w"))
j=m==null?a5:m
if(j==null)j=10
m=A.O(n.h(0,"h"))
i=m==null?a5:m
if(i==null)i=10
a6.a=!1
m=n.h(0,"group")
h=A.a(m==null?"":m)
g=A.y(t.N,t.a6)
if(!a8&&h.length!==0)for(m=a4.d,f=m.length,e=0;e<m.length;m.length===f||(0,A.D)(m),++e){d=m[e]
if(A.a(d.h(0,"group"))===h){c=A.a(d.h(0,"id"))
b=A.O(d.h(0,"x"))
if(b==null)b=a5
if(b==null)b=0
a=A.O(d.h(0,"y"))
if(a==null)a=a5
g.j(0,c,new A.R(b,a==null?0:a))}}m=a4.d
f=new A.kT(m,n)
a0=f.$1(!0)
a1=f.$1(!1)
a6.b=a6.c=null
a2=A.a0(new A.kU(a6,r,o,q,a8,n,new A.kX(),j,i,a4.e,new A.kS(),l,a0,k,a1,new A.kW(a6,p),g,m,p))
a3=A.wX()
a3.b=A.a0(new A.kV(a6,s,a2,a3,n,a4.f,a4.r))
n=v.G
n.document.addEventListener("mousemove",a2)
n.document.addEventListener("mouseup",a3.aN())},
$S:104}
A.kX.prototype={
$1(a){return B.c.fw(a)},
$S:105}
A.kT.prototype={
$1(a){var s,r,q,p,o,n,m,l,k=A.e([0,50,100],t.eQ),j=a?"x":"y",i=a?"w":"h"
for(s=this.a,r=s.length,q=this.b,p=0;p<s.length;s.length===r||(0,A.D)(s),++p){o=s[p]
if(A.a(o.h(0,"id"))===A.a(q.h(0,"id")))continue
n=A.O(o.h(0,j))
m=n==null?null:n
if(m==null)m=0
n=A.O(o.h(0,i))
l=n==null?null:n
if(l==null)l=0
k.push(m)
k.push(m+l/2)
k.push(m+l)}return k},
$S:106}
A.kS.prototype={
$3(a,b,c){var s,r,q,p,o,n,m,l,k,j,i=B.c.fw(a)
for(s=c.length,r=b/2,q=null,p=1,o=0;o<s;++o){n=c[o]
for(m=[n,n-r],l=0;l<2;++l){k=m[l]
j=Math.abs(k-a)
if(j<p){p=j
q=n
i=k}}}return new A.R(i,q)},
$S:107}
A.kW.prototype={
$2(a,b){var s,r,q=this.a,p=a?q.c:q.b
if(p!=null)p.remove()
if(a)q.c=null
else q.b=null
if(b==null)return
s=A.j("div",null,null)
p=s.style
r=A.a(b)
r=a?"position:absolute;top:0;bottom:0;left:"+r+"%;width:1px;background:#e53e3e;pointer-events:none;z-index:60;":"position:absolute;left:0;right:0;top:"+r+"%;height:1px;background:#e53e3e;pointer-events:none;z-index:60;"
p.cssText=r
this.b.append(s)
if(a)q.c=s
else q.b=s},
$S:108}
A.kU.prototype={
$1(a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=a.c,a1=(a3.clientX-a.b)/a0.width*100,a2=(a3.clientY-a.d)/a0.height*100
if(Math.abs(a1)>0.3||Math.abs(a2)>0.3)a.a.a=!0
a0=a.f
s=a.y
if(a.e){r=a.r
a0.j(0,"w",r.$1(B.c.T(a.w+a1,2,100)))
a0.j(0,"h",r.$1(B.c.T(a.x+a2,2,100)))
s.style.width=A.a(a0.h(0,"w"))+"%"
s.style.height=A.a(a0.h(0,"h"))+"%"}else{q=A.ba(a0.h(0,"w"))
p=A.ba(a0.h(0,"h"))
r=a.z
o=a.Q
n=r.$3(o+a1,q,a.as)
m=a.at
l=r.$3(m+a2,p,a.ax)
a0.j(0,"x",B.c.T(n.a,0,100-q))
a0.j(0,"y",B.c.T(l.a,0,100-p))
r=a.ay
r.$2(!0,n.b)
r.$2(!1,l.b)
s.style.left=A.a(a0.h(0,"x"))+"%"
s.style.top=A.a(a0.h(0,"y"))+"%"
s=a.ch
if(s.a!==0){k=A.ba(a0.h(0,"x"))-o
j=A.ba(a0.h(0,"y"))-m
for(r=a.CW,o=r.length,m=a.cx,i=0;i<r.length;r.length===o||(0,A.D)(r),++i){h=r[i]
g=A.a(h.h(0,"id"))
f=s.h(0,g)
if(f==null||g===A.a(a0.h(0,"id")))continue
e=A.O(h.h(0,"w"))
d=e==null?null:e
if(d==null)d=10
e=A.O(h.h(0,"h"))
c=e==null?null:e
if(c==null)c=10
h.j(0,"x",B.c.T(f.a+k,0,100-d))
h.j(0,"y",B.c.T(f.b+j,0,100-c))
b=m.querySelector('[data-frame-id="'+A.a(h.h(0,"id"))+'"]')
if(b!=null)e=A.aq(b,"HTMLElement")
else e=!1
if(e){b.style.left=A.a(h.h(0,"x"))+"%"
b.style.top=A.a(h.h(0,"y"))+"%"}}}}},
$S:0}
A.kV.prototype={
$1(a){var s,r,q=this,p=v.G
p.document.removeEventListener("mousemove",q.c)
p.document.removeEventListener("mouseup",q.d.aN())
p=q.a
s=p.c
if(s!=null)s.remove()
s=p.b
if(s!=null)s.remove()
s=q.b;--s.cx
if(p.a)s.G()
else{r=A.a(q.e.h(0,"id"))
if(a.shiftKey){p=s.Q
if(p.E(0,r))p.t(0,r)
else p.A(0,r)}else{p=s.Q
p.q(0)
p.A(0,r)}s.y=q.f
s.z=q.r
s.G()}},
$S:0}
A.kP.prototype={
$1(a){return this.a.$2(a,!1)},
$S:0}
A.kQ.prototype={
$1(a){a.stopPropagation()
this.a.$2(a,!0)},
$S:2}
A.lu.prototype={
$1(a){return this.fN(a)},
fN(a){var s=0,r=A.r(t.H),q=1,p=[],o=[],n=this,m,l,k,j
var $async$$1=A.t(function(b,c){if(b===1){p.push(c)
s=q}for(;;)switch(s){case 0:j=n.b
j.disabled=!0
q=2
l=n.c
k=n.d
s=n.a.a==="svg"?5:7
break
case 5:A.rP("data:image/svg+xml;charset=utf-8,"+A.eC(2,A.rQ(l,k,1),B.k,!1),"flatplan-"+Date.now()+".svg")
n.e.$1("SVG downloaded.")
s=6
break
case 7:s=8
return A.k(A.lv(l,k),$async$$1)
case 8:m=c
l=n.e
if(m==null)l.$2("PNG export failed \u2014 image may be cross-origin.",!0)
else{A.rP(m,"flatplan-"+Date.now()+".png")
l.$1("PNG downloaded.")}case 6:o.push(4)
s=3
break
case 2:o=[1]
case 3:q=1
j.disabled=!1
s=o.pop()
break
case 4:return A.p(null,r)
case 1:return A.o(p.at(-1),r)}})
return A.q($async$$1,r)},
$S:14}
A.lw.prototype={
$1(a){var s=a.h(0,1),r=a.h(0,2)
if(r==null)r=""
return"<"+A.a(s)+r+" />"},
$S:4}
A.lt.prototype={
$1(a){var s,r,q=a.h(0,1)
q.toString
if(B.ch.E(0,q)){q=a.h(0,0)
q.toString
return q}s=v.G.document.createElement("div")
q=a.h(0,0)
q.toString
s.innerHTML=q
r=s.textContent
if(r==null){q=a.h(0,0)
q.toString
r=q}if(B.a.E(r,"&"))r=A.au(r,"&","&amp;")
return r},
$S:4}
A.mD.prototype={
$1(a){return a.v(0,t.N,t.z)},
$S:3}
A.mE.prototype={
$1(a){var s=a.h(0,"url")
return!this.a.E(0,A.a(s==null?"":s))},
$S:6}
A.mF.prototype={
$1(a){var s,r,q,p=a.target,o=p==null,n=o?null:p.closest("[data-ip]"),m=!o&&p.classList.contains("opa-picker-backdrop")
o=n==null
if(o&&!m)return
s=o?null:n.getAttribute("data-ip")
if(s==null)s=m?"close":""
if(s==="close")A.qA()
else if(s==="pick"){r=o?null:n.getAttribute("data-url")
if(r==null)r=""
q=$.qy
A.qA()
if(r.length!==0)if(q!=null)q.$1(r)}else if(s==="upload")A.fG()},
$S:2}
A.mT.prototype={
$0(){var s,r,q=this.a
if(q.length===0)return
s=this.b
r="<p>"+A.fI(B.b.aG(q,"\n"))+"</p>"
s.a+=r
B.b.q(q)},
$S:1}
A.mU.prototype={
$1(a){var s,r
if(a.length===0)return
s=this.a
r="<blockquote><p>"+A.fI(B.b.aG(a,"\n"))+"</p></blockquote>"
s.a+=r
B.b.q(a)},
$S:110}
A.mH.prototype={
$1(a){var s=this.a,r=a.V(0)
r.toString
s.push(r)
return"\x03"+(s.length-1)+"\x04"},
$S:4}
A.mI.prototype={
$1(a){var s=a.V(1)
s.toString
return"\x01"+s.charCodeAt(0)+"\x02"},
$S:4}
A.mJ.prototype={
$1(a){var s,r=a.V(2)
r.toString
s=A.t4(r)
if(s==null){r=a.V(0)
r.toString
return r}return'<img src="'+s+'" alt="'+A.a(a.V(1))+'">'},
$S:4}
A.mL.prototype={
$1(a){var s,r=a.V(2)
r.toString
s=A.t4(r)
if(s==null){r=a.V(1)
r.toString
return r}return'<a href="'+s+'">'+A.a(a.V(1))+"</a>"},
$S:4}
A.mM.prototype={
$1(a){return"<code>"+A.a(a.V(1))+"</code>"},
$S:4}
A.mN.prototype={
$1(a){return"<strong>"+A.a(a.V(1))+"</strong>"},
$S:4}
A.mO.prototype={
$1(a){return"<strong>"+A.a(a.V(1))+"</strong>"},
$S:4}
A.mP.prototype={
$1(a){return"<em>"+A.a(a.V(1))+"</em>"},
$S:4}
A.mQ.prototype={
$1(a){return"<em>"+A.a(a.V(1))+"</em>"},
$S:4}
A.mR.prototype={
$1(a){return"<s>"+A.a(a.V(1))+"</s>"},
$S:4}
A.mS.prototype={
$1(a){var s,r=a.V(1)
r.toString
s=A.cf(r,null)
return A.wt(A.as(s==null?0:s))},
$S:4}
A.mK.prototype={
$1(a){var s=a.V(1)
s.toString
return this.a[A.r6(s)]},
$S:4}
A.ml.prototype={
X(){return"LoginRenderMode."+this.b}}
A.px.prototype={
$1(a){a.preventDefault()
this.a.remove()},
$S:0}
A.py.prototype={
$1(a){var s=this.a
if(J.B(a.target,s))s.remove()},
$S:0}
A.oY.prototype={
$1(a){var s=this.a
if(s.readOnly)s.readOnly=!1},
$S:2}
A.p7.prototype={
$1(a){a.preventDefault()
A.pA(this.a,this.b,"register")},
$S:0}
A.p8.prototype={
$1(a){a.preventDefault()
A.pA(this.a,this.b,"magic")},
$S:0}
A.p9.prototype={
$1(a){var s=this
a.preventDefault()
A.xZ(s.a.value,s.b.value,s.c,s.d,s.e)},
$S:0}
A.pa.prototype={
$1(a){a.preventDefault()
A.pA(this.a,this.b,"login")},
$S:0}
A.pb.prototype={
$1(a){var s=this
a.preventDefault()
A.y_(s.a.value,s.b,s.c,s.d,s.e)},
$S:0}
A.pc.prototype={
$1(a){a.preventDefault()
A.pA(this.a,this.b,"login")},
$S:0}
A.pd.prototype={
$1(a){var s=this
a.preventDefault()
A.y0(s.a.value,s.b.value,s.c.value,s.d.value,s.e,s.f,s.r)},
$S:0}
A.pg.prototype={
$1(a){var s,r,q,p=null,o="refresh_token",n=t.P.a(B.e.U(a,p))
if(n.h(0,"token")!=null){s=v.G
r=s.window.localStorage
r.setItem("auth_token",A.aP(n.h(0,"token")))
if(n.h(0,o)!=null)r.setItem("refresh_token",A.aP(n.h(0,o)))
r.setItem("current_user",B.e.a3(n.h(0,"user"),p))
q=$.C;(q==null?$.C=new A.Q(A.e([],t.a)):q).b4("User action: login_success",p,p,p)
if(!this.a)s.document.getElementById("login-modal").remove()
s.window.location.href=A.ua()}else{this.b.disabled=!1
s=this.c
q=A.bT(n.h(0,"message"))
if(q==null)q="Login failed"
s.textContent=q
s.style.display="block"}},
$S:18}
A.ph.prototype={
$1(a){var s,r
this.a.disabled=!1
s=this.b
s.textContent=A.qZ(a,"An error occurred. Please try again.")
s.style.display="block"
s=A.a(a)
r=$.C
if(r==null)r=$.C=new A.Q(A.e([],t.a))
r.aF("Login failed: "+s,null,null,null)},
$S:9}
A.pi.prototype={
$1(a){var s,r,q,p,o=null
this.a.disabled=!1
s=A.bT(t.P.a(B.e.U(a,o)).h(0,"dev_url"))
r=s!=null&&s.length!==0
q=this.b
if(r){q.textContent="No mail transport configured \u2014 dev sign-in link: "
p=v.G.document.createElement("a")
p.href=s
p.textContent="Sign in"
q.appendChild(p)}else q.textContent="Check your email \u2014 the sign-in link works once and expires in 15 minutes."
q.style.display="block"
r=$.C;(r==null?$.C=new A.Q(A.e([],t.a)):r).b4("User action: magic_link_sent",o,o,o)},
$S:18}
A.pj.prototype={
$1(a){var s,r
this.a.disabled=!1
s=this.b
s.textContent=A.qZ(a,"An error occurred. Please try again.")
s.style.display="block"
s=A.a(a)
r=$.C
if(r==null)r=$.C=new A.Q(A.e([],t.a))
r.aF("Magic-link request failed: "+s,null,null,null)},
$S:9}
A.pk.prototype={
$1(a){var s,r,q,p=null,o="refresh_token",n=t.P.a(B.e.U(a,p))
if(n.h(0,"token")!=null){s=v.G
r=s.window.localStorage
r.setItem("auth_token",A.aP(n.h(0,"token")))
if(n.h(0,o)!=null)r.setItem("refresh_token",A.aP(n.h(0,o)))
r.setItem("current_user",B.e.a3(n.h(0,"user"),p))
q=$.C;(q==null?$.C=new A.Q(A.e([],t.a)):q).b4("User action: register_success",p,p,p)
if(!this.a)s.document.getElementById("login-modal").remove()
s.window.location.href=A.ua()}else{s=this.b
q=A.bT(n.h(0,"message"))
if(q==null)q="Registration failed"
s.textContent=q
s.style.display="block"
this.c.disabled=!1}},
$S:18}
A.pl.prototype={
$1(a){var s,r=this.a
r.textContent=A.qZ(a,"An error occurred. Please try again.")
r.style.display="block"
this.b.disabled=!1
r=A.a(a)
s=$.C
if(s==null)s=$.C=new A.Q(A.e([],t.a))
s.aF("Registration failed: "+r,null,null,null)},
$S:9}
A.qe.prototype={}
A.eb.prototype={$ibL:1}
A.o0.prototype={
$1(a){return this.a.$1(a)},
$S:0}
A.q0.prototype={
$0(){return A.z8()},
$S:1}
A.q_.prototype={
$0(){},
$S:1};(function aliases(){var s=A.dR.prototype
s.h6=s.b5
s=A.f3.prototype
s.dB=s.B
s=A.bC.prototype
s.h3=s.R
s=J.bF.prototype
s.h4=s.l
s=A.ch.prototype
s.h7=s.bc
s=A.E.prototype
s.h5=s.aU
s=A.df.prototype
s.h2=s.kc
s=A.er.prototype
s.h8=s.B})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_1,q=hunkHelpers._instance_0u,p=hunkHelpers._instance_1u,o=hunkHelpers._instance_2u,n=hunkHelpers._static_0,m=hunkHelpers.installInstanceTearOff
s(A,"xU","yH",112)
r(A,"xT","yj",11)
q(A.eN.prototype,"gcT","ja",1)
q(A.eV.prototype,"gfg","kt",1)
p(A.ft.prototype,"giy","iz",27)
var l
q(l=A.fb.prototype,"gbZ","R",1)
p(l,"gkl","km",96)
p(l,"gew","j_",102)
p(l,"gjh","ji",10)
p(l,"gjc","jd",10)
p(l,"gjj","jk",10)
p(A.h8.prototype,"giE","iF",8)
p(A.fw.prototype,"ghi","hj",32)
p(A.co.prototype,"ghg","hh",47)
p(A.h0.prototype,"gic","ie",8)
p(A.fL.prototype,"gjW","jX",8)
o(l=A.eW.prototype,"gkw","kx",48)
q(l,"ghL","hM",1)
q(l,"giC","iD",1)
p(l=A.dR.prototype,"giG","iH",8)
p(l,"giI","iJ",8)
p(l=A.fl.prototype,"ghl","hm",8)
p(l,"ge8","i7",0)
p(A.fh.prototype,"giK","iL",0)
p(A.f5.prototype,"giw","ix",0)
p(A.ff.prototype,"gjV","f2",20)
q(l=A.bC.prototype,"gbZ","R",1)
p(l,"gi4","i5",57)
q(A.cD.prototype,"gbZ","R",1)
s(J,"y5","w5",113)
p(A.aM.prototype,"gjA","I",58)
r(A,"yB","wS",12)
r(A,"yC","wT",12)
r(A,"yD","wU",12)
n(A,"uk","yt",1)
s(A,"yF","yl",22)
n(A,"yE","yk",1)
o(A.F.prototype,"ghz","hA",22)
q(A.cW.prototype,"giA","iB",1)
r(A,"yL","xR",33)
q(A.ee.prototype,"gjz","B",1)
r(A,"yM","wQ",13)
q(l=A.f2.prototype,"gia","ib",1)
m(l,"gey",0,1,null,["$2","$1"],["bm","ez"],82,0,0)
q(l,"gir","aZ",5)
q(A.bB.prototype,"giQ","cN",1)
q(l=A.fd.prototype,"gfu","G",1)
q(l,"gjb","eF",1)
q(l,"giW","cP",1)
r(A,"z0","wr",76)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.n,null)
q(A.n,[A.eN,A.i2,A.c0,A.i9,A.ne,A.cg,A.dY,A.c4,A.iv,A.dR,A.nl,A.dd,A.eZ,A.f4,A.n0,A.cT,A.fR,A.dX,A.o_,A.lF,A.j4,A.fk,A.lO,A.lN,A.lM,A.f6,A.dg,A.cj,A.d,A.cE,A.c5,A.dn,A.K,A.da,A.ft,A.b4,A.m7,A.f_,A.mV,A.dO,A.mx,A.i8,A.fw,A.co,A.h0,A.fL,A.f7,A.n6,A.mX,A.eW,A.mZ,A.fv,A.nQ,A.oV,A.b9,A.cV,A.cY,A.oc,A.mY,A.qB,A.n1,A.hT,A.di,A.jh,A.ji,A.na,A.n9,A.hb,A.mr,A.mW,A.lT,A.lU,A.iy,A.np,A.fl,A.eQ,A.f3,A.f5,A.j7,A.iD,A.fi,A.ff,A.lL,A.nI,A.bC,A.h2,A.qm,J.J,A.dS,J.cx,A.eT,A.G,A.E,A.nc,A.b6,A.bH,A.h4,A.fT,A.f8,A.b8,A.dk,A.fY,A.cZ,A.cB,A.bQ,A.bp,A.nr,A.mz,A.dj,A.ep,A.mi,A.dy,A.cG,A.fu,A.lV,A.eg,A.h6,A.fV,A.qL,A.h9,A.hz,A.aV,A.hf,A.et,A.oG,A.dC,A.hx,A.e0,A.d_,A.am,A.cQ,A.by,A.ch,A.e5,A.bP,A.F,A.h7,A.hc,A.nY,A.hn,A.cW,A.hv,A.oX,A.hh,A.on,A.cX,A.hm,A.hy,A.dE,A.hl,A.fU,A.eX,A.df,A.nO,A.ij,A.eU,A.hs,A.ol,A.nX,A.oF,A.hA,A.eD,A.aD,A.aE,A.fJ,A.dT,A.bO,A.bj,A.U,A.I,A.hw,A.a6,A.eA,A.ny,A.ht,A.bK,A.my,A.f9,A.hu,A.ci,A.it,A.fE,A.az,A.cH,A.cS,A.ce,A.cO,A.ib,A.ii,A.no,A.f2,A.Q,A.n8,A.id,A.nd,A.mk,A.dD,A.nx,A.bB,A.hi,A.h3,A.fd,A.qe,A.eb])
q(A.c0,[A.iw,A.i7,A.i3,A.i4,A.i5,A.p4,A.nh,A.il,A.im,A.ip,A.j5,A.j8,A.q7,A.j9,A.nZ,A.j6,A.ix,A.pB,A.pK,A.pL,A.pM,A.pJ,A.lE,A.lG,A.lD,A.iE,A.pp,A.pq,A.pr,A.ps,A.pt,A.pu,A.pv,A.pw,A.m3,A.m4,A.m5,A.m6,A.md,A.mh,A.jg,A.jc,A.jf,A.jd,A.nT,A.nS,A.nU,A.mp,A.nE,A.nF,A.nG,A.nH,A.n7,A.nR,A.oW,A.oq,A.ot,A.ou,A.ov,A.ow,A.ox,A.oy,A.n4,A.jj,A.j3,A.mt,A.nq,A.iB,A.ir,A.nn,A.lY,A.pR,A.pT,A.oH,A.nL,A.nK,A.p_,A.oI,A.oJ,A.lJ,A.oa,A.nj,A.oE,A.oD,A.of,A.mn,A.oj,A.pY,A.q5,A.q6,A.m1,A.pF,A.iJ,A.iK,A.iL,A.iP,A.iS,A.iT,A.iU,A.iV,A.iW,A.iX,A.iY,A.iN,A.iO,A.hW,A.hX,A.hY,A.i_,A.i0,A.i1,A.lx,A.ly,A.lz,A.lA,A.jA,A.jB,A.kY,A.kZ,A.jz,A.kO,A.kN,A.ls,A.l9,A.la,A.lb,A.li,A.l8,A.lj,A.lk,A.ll,A.l6,A.lm,A.ln,A.l2,A.lo,A.lp,A.lc,A.ld,A.le,A.lf,A.lg,A.kK,A.kF,A.kM,A.kE,A.kD,A.kB,A.kC,A.kJ,A.kt,A.ku,A.k7,A.k8,A.kk,A.km,A.jQ,A.kn,A.ko,A.kp,A.kq,A.kr,A.ks,A.ka,A.k4,A.k6,A.k1,A.k3,A.kb,A.kc,A.kd,A.jY,A.ke,A.kf,A.jE,A.kg,A.kh,A.ki,A.kj,A.jD,A.kl,A.jC,A.l_,A.l0,A.jq,A.js,A.ju,A.jw,A.ky,A.kz,A.kw,A.kA,A.kX,A.kT,A.kS,A.kU,A.kV,A.kP,A.kQ,A.lu,A.lw,A.lt,A.mD,A.mE,A.mF,A.mU,A.mH,A.mI,A.mJ,A.mL,A.mM,A.mN,A.mO,A.mP,A.mQ,A.mR,A.mS,A.mK,A.px,A.py,A.oY,A.p7,A.p8,A.p9,A.pa,A.pb,A.pc,A.pd,A.pg,A.ph,A.pi,A.pj,A.pk,A.pl,A.o0])
q(A.iw,[A.i6,A.nf,A.ng,A.io,A.mw,A.mC,A.pW,A.lH,A.p3,A.me,A.mf,A.mg,A.m9,A.ma,A.mb,A.mq,A.or,A.os,A.od,A.n2,A.n3,A.jm,A.jl,A.jk,A.mu,A.pm,A.nJ,A.q3,A.nM,A.nN,A.oK,A.lI,A.o1,A.o6,A.o5,A.o3,A.o2,A.o9,A.o8,A.o7,A.nk,A.nV,A.oo,A.oC,A.pz,A.oS,A.oR,A.iu,A.pG,A.j0,A.j1,A.j_,A.iR,A.iQ,A.iZ,A.iM,A.ie,A.hZ,A.hV,A.lr,A.lq,A.l7,A.l5,A.l3,A.l4,A.l1,A.lh,A.kG,A.kH,A.kI,A.jU,A.jS,A.jR,A.jF,A.jP,A.jO,A.jN,A.jM,A.jL,A.jK,A.jJ,A.k5,A.k2,A.k0,A.jZ,A.k_,A.jX,A.jW,A.jV,A.jT,A.jI,A.jH,A.jG,A.kx,A.mT,A.q0,A.q_])
r(A.ik,A.dR)
r(A.eV,A.nl)
q(A.eV,[A.cy,A.cz])
q(A.dd,[A.cb,A.cd])
q(A.n0,[A.mv,A.mB])
q(A.cT,[A.ca,A.cc])
q(A.dX,[A.fD,A.fF])
q(A.o_,[A.bY,A.c1,A.eP,A.dr,A.dw,A.m2,A.be,A.h1,A.e_,A.bn,A.bJ,A.dP,A.eR,A.dc,A.bm,A.ml])
r(A.fa,A.j4)
q(A.ix,[A.pH,A.pV,A.iG,A.iF,A.mc,A.m8,A.je,A.iC,A.is,A.lX,A.pS,A.p0,A.pD,A.lK,A.ob,A.oB,A.oe,A.mj,A.mm,A.mo,A.oi,A.om,A.oO,A.nA,A.nz,A.oN,A.oM,A.q1,A.kL,A.k9,A.kv,A.jy,A.jo,A.jp,A.jr,A.jt,A.jv,A.jx,A.kR,A.kW])
q(A.d,[A.e9,A.bN,A.m,A.bk,A.bx,A.br,A.aY,A.cm,A.h5,A.bR])
q(A.K,[A.ay,A.bE,A.bu,A.fr,A.fX,A.fS,A.he,A.dv,A.eO,A.aT,A.dZ,A.fW,A.bs,A.f0])
q(A.ay,[A.fg,A.dl,A.dm])
r(A.fb,A.mV)
r(A.h8,A.i8)
r(A.hC,A.nQ)
r(A.op,A.hC)
q(A.n9,[A.j2,A.ms])
r(A.iI,A.hb)
q(A.iI,[A.nb,A.fj,A.n5])
q(A.fj,[A.lP,A.hU,A.jn])
q(A.f3,[A.iA,A.fh])
q(A.bC,[A.hd,A.cD])
q(J.J,[J.fq,J.ds,J.du,J.c7,J.c8,J.c6,J.bD])
q(J.du,[J.bF,J.u,A.cJ,A.dI])
q(J.bF,[J.fK,J.bw,J.ar])
r(J.fp,A.dS)
r(J.lW,J.u)
q(J.c6,[J.cF,J.dt])
q(A.bN,[A.bZ,A.eE])
r(A.ea,A.bZ)
r(A.e3,A.eE)
r(A.c_,A.e3)
q(A.G,[A.bg,A.aM,A.ec,A.hj])
r(A.cR,A.E)
r(A.cA,A.cR)
q(A.m,[A.ac,A.c3,A.ah,A.aU,A.dx,A.cl,A.ef])
q(A.ac,[A.dV,A.a1,A.dA,A.hk])
r(A.c2,A.bk)
r(A.cC,A.br)
q(A.cZ,[A.ho,A.hp,A.hq])
q(A.ho,[A.R,A.hr])
q(A.hp,[A.cq,A.el,A.em])
r(A.en,A.hq)
q(A.cB,[A.a_,A.dp])
q(A.bp,[A.de,A.eo])
q(A.de,[A.bh,A.dq])
r(A.dL,A.bu)
q(A.nn,[A.ni,A.db])
r(A.c9,A.aM)
r(A.cI,A.cJ)
q(A.dI,[A.dG,A.cK])
q(A.cK,[A.eh,A.ej])
r(A.ei,A.eh)
r(A.dH,A.ei)
r(A.ek,A.ej)
r(A.aG,A.ek)
q(A.dH,[A.fx,A.fy])
q(A.aG,[A.fz,A.fA,A.fB,A.dJ,A.fC,A.dK,A.bl])
r(A.eu,A.he)
r(A.eq,A.cQ)
r(A.e6,A.eq)
r(A.Y,A.e6)
r(A.e7,A.by)
r(A.cU,A.e7)
q(A.ch,[A.es,A.e1])
r(A.aA,A.e5)
r(A.e8,A.hc)
r(A.oA,A.oX)
r(A.ed,A.ec)
r(A.cn,A.eo)
r(A.ez,A.dE)
r(A.bM,A.ez)
r(A.er,A.fU)
r(A.ee,A.er)
q(A.eX,[A.ig,A.jb,A.lZ])
q(A.df,[A.ih,A.hg,A.m0,A.m_,A.nD,A.nC])
q(A.ij,[A.nP,A.nW,A.hB])
r(A.oQ,A.nP)
r(A.fs,A.dv)
r(A.oh,A.eU)
r(A.ok,A.ol)
r(A.nB,A.jb)
r(A.hD,A.hA)
r(A.oT,A.hD)
q(A.aT,[A.dQ,A.fm])
r(A.ha,A.eA)
q(A.fE,[A.cL,A.bq])
s(A.hb,A.iy)
s(A.hC,A.oV)
s(A.cR,A.fY)
s(A.eE,A.E)
s(A.eh,A.E)
s(A.ei,A.dk)
s(A.ej,A.E)
s(A.ek,A.dk)
s(A.ez,A.hy)
s(A.hD,A.fU)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{f:"int",l:"double",uw:"num",c:"String",H:"bool",I:"Null",v:"List",n:"Object",x:"Map",h:"JSObject"},mangledNames:{},types:["~(h)","~()","I(h)","x<c,@>(x<@,@>)","c(dF)","M<~>()","H(x<c,@>)","H(b4)","~(f)","I(@)","~(H)","~(eS?)","~(~())","c(c)","M<~>(h)","H(@)","l(x<c,@>)","l(l,l)","I(c)","h(n?)","h?(f)","~(@)","~(n,aW)","~(c,@)","x<c,@>()","I(n,aW)","v<h>()","H(az)","az()","M<I>()","M<h>([h?])","~(v<h>,h)","~(c)","@(@)","@(c)","I()","@()","v<x<c,@>>()","h([h?])","l(c)","~(~)","f(x<c,@>,x<c,@>)","~(n?,n?)","H(f,f)","~(v<n?>)","~(bl)","co()","~(ar)","~(h,v<ce>)","~({allowPlatformDefault:H})","cV()","cY()","aD()","H(qD)","~(l)","w2?()","M<+(c,ay?)>()","~(bq?)","H(n?)","c5(@)","@(@,c)","cE(@)","U<f,c>(U<c,c>)","M<bK>(c,x<c,c>)","I(~())","cy(cb)","f(h)","I(@,aW)","~(f,@)","h()","~(@,@)","I(ar,ar)","I(n?)","M<h>()","x<c,c>(x<c,c>,c)","0&(c,f?)","c(x<c,@>)","n?(n?)","ci()","c(f)","M<~>([h?])","I(@,@)","~(c[H])","ca()","cc()","~(n?)","I(~)","M<c>()","~(f{withBack!H})","c(n?)","x<c,@>?()","f()","~(f,H(b4))","~(c,~())","cg?(bf,c,c)","~(c,c?)","~(cS)","h(c,h)","~(h,c,c)","~(h,c,v<+(c,c)>,c)","l(x<c,@>,c)","l(l,x<c,@>)","~(be)","bf(n?)","~(h,H)","l(l)","v<l>(H)","+(l,l?)(l,l,v<l>)","~(H,l?)","I(u<n?>,h)","~(v<c>)","cz(cd)","c(c,c)","f(@,@)","c?(c)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"2;":(a,b)=>c=>c instanceof A.R&&a.b(c.a)&&b.b(c.b),"2;h,w":(a,b)=>c=>c instanceof A.hr&&a.b(c.a)&&b.b(c.b),"3;":(a,b,c)=>d=>d instanceof A.cq&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;data,event,timeStamp":(a,b,c)=>d=>d instanceof A.el&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"3;h,label,w":(a,b,c)=>d=>d instanceof A.em&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"4;queue,started,target,timer":a=>b=>b instanceof A.en&&A.za(a,b.a)}}
A.xg(v.typeUniverse,JSON.parse('{"ar":"bF","fK":"bF","bw":"bF","zA":"cJ","cy":{"qt":[]},"cz":{"qu":[]},"cb":{"dd":["h"]},"cd":{"dd":["h"]},"vG":{"vH":[]},"ca":{"cT":[]},"cc":{"cT":[]},"ay":{"K":[]},"fD":{"dX":["qt","cb"]},"fF":{"dX":["qu","cd"]},"fk":{"rS":[]},"e9":{"d":["1"],"d.E":"1"},"fg":{"ay":[],"K":[]},"dl":{"ay":[],"K":[]},"dm":{"ay":[],"K":[]},"hd":{"bC":[]},"cD":{"bC":[]},"u":{"v":["1"],"m":["1"],"J":[],"h":[],"d":["1"]},"fq":{"J":[],"H":[],"L":[]},"ds":{"J":[],"I":[],"L":[]},"du":{"J":[],"h":[]},"bF":{"J":[],"h":[]},"c7":{"J":[]},"c8":{"J":[]},"fp":{"dS":[]},"lW":{"u":["1"],"v":["1"],"m":["1"],"J":[],"h":[],"d":["1"]},"c6":{"l":[],"J":[]},"cF":{"l":[],"f":[],"J":[],"L":[]},"dt":{"l":[],"J":[],"L":[]},"bD":{"c":[],"J":[],"L":[]},"bN":{"d":["2"]},"bZ":{"bN":["1","2"],"d":["2"],"d.E":"2"},"ea":{"bZ":["1","2"],"bN":["1","2"],"m":["2"],"d":["2"],"d.E":"2"},"e3":{"E":["2"],"v":["2"],"bN":["1","2"],"m":["2"],"d":["2"]},"c_":{"e3":["1","2"],"E":["2"],"v":["2"],"bN":["1","2"],"m":["2"],"d":["2"],"E.E":"2","d.E":"2"},"bg":{"G":["3","4"],"x":["3","4"],"G.V":"4","G.K":"3"},"bE":{"K":[]},"cA":{"E":["f"],"v":["f"],"m":["f"],"d":["f"],"E.E":"f"},"m":{"d":["1"]},"ac":{"m":["1"],"d":["1"]},"dV":{"ac":["1"],"m":["1"],"d":["1"],"d.E":"1","ac.E":"1"},"bk":{"d":["2"],"d.E":"2"},"c2":{"bk":["1","2"],"m":["2"],"d":["2"],"d.E":"2"},"a1":{"ac":["2"],"m":["2"],"d":["2"],"d.E":"2","ac.E":"2"},"bx":{"d":["1"],"d.E":"1"},"br":{"d":["1"],"d.E":"1"},"cC":{"br":["1"],"m":["1"],"d":["1"],"d.E":"1"},"c3":{"m":["1"],"d":["1"],"d.E":"1"},"aY":{"d":["1"],"d.E":"1"},"cR":{"E":["1"],"v":["1"],"m":["1"],"d":["1"]},"cB":{"x":["1","2"]},"a_":{"cB":["1","2"],"x":["1","2"]},"cm":{"d":["1"],"d.E":"1"},"dp":{"cB":["1","2"],"x":["1","2"]},"de":{"bp":["1"],"m":["1"],"d":["1"]},"bh":{"bp":["1"],"m":["1"],"d":["1"]},"dq":{"bp":["1"],"m":["1"],"d":["1"]},"dL":{"bu":[],"K":[]},"fr":{"K":[]},"fX":{"K":[]},"ep":{"aW":[]},"fS":{"K":[]},"aM":{"G":["1","2"],"x":["1","2"],"G.V":"2","G.K":"1"},"ah":{"m":["1"],"d":["1"],"d.E":"1"},"aU":{"m":["1"],"d":["1"],"d.E":"1"},"dx":{"m":["U<1,2>"],"d":["U<1,2>"],"d.E":"U<1,2>"},"c9":{"aM":["1","2"],"G":["1","2"],"x":["1","2"],"G.V":"2","G.K":"1"},"eg":{"fQ":[],"dF":[]},"h5":{"d":["fQ"],"d.E":"fQ"},"fV":{"dF":[]},"bl":{"aG":[],"nw":[],"E":["f"],"v":["f"],"aF":["f"],"m":["f"],"J":[],"h":[],"d":["f"],"L":[],"E.E":"f"},"cJ":{"J":[],"h":[],"bf":[],"L":[]},"cI":{"J":[],"h":[],"bf":[],"L":[]},"dI":{"J":[],"h":[]},"hz":{"bf":[]},"dG":{"eS":[],"J":[],"h":[],"L":[]},"cK":{"aF":["1"],"J":[],"h":[]},"dH":{"E":["l"],"v":["l"],"aF":["l"],"m":["l"],"J":[],"h":[],"d":["l"]},"aG":{"E":["f"],"v":["f"],"aF":["f"],"m":["f"],"J":[],"h":[],"d":["f"]},"fx":{"lB":[],"E":["l"],"v":["l"],"aF":["l"],"m":["l"],"J":[],"h":[],"d":["l"],"L":[],"E.E":"l"},"fy":{"lC":[],"E":["l"],"v":["l"],"aF":["l"],"m":["l"],"J":[],"h":[],"d":["l"],"L":[],"E.E":"l"},"fz":{"aG":[],"lQ":[],"E":["f"],"v":["f"],"aF":["f"],"m":["f"],"J":[],"h":[],"d":["f"],"L":[],"E.E":"f"},"fA":{"aG":[],"lR":[],"E":["f"],"v":["f"],"aF":["f"],"m":["f"],"J":[],"h":[],"d":["f"],"L":[],"E.E":"f"},"fB":{"aG":[],"lS":[],"E":["f"],"v":["f"],"aF":["f"],"m":["f"],"J":[],"h":[],"d":["f"],"L":[],"E.E":"f"},"dJ":{"aG":[],"nt":[],"E":["f"],"v":["f"],"aF":["f"],"m":["f"],"J":[],"h":[],"d":["f"],"L":[],"E.E":"f"},"fC":{"aG":[],"nu":[],"E":["f"],"v":["f"],"aF":["f"],"m":["f"],"J":[],"h":[],"d":["f"],"L":[],"E.E":"f"},"dK":{"aG":[],"nv":[],"E":["f"],"v":["f"],"aF":["f"],"m":["f"],"J":[],"h":[],"d":["f"],"L":[],"E.E":"f"},"et":{"tp":[]},"he":{"K":[]},"eu":{"bu":[],"K":[]},"by":{"bL":["1"]},"hx":{"to":[]},"e0":{"eY":["1"]},"bR":{"d":["1"],"d.E":"1"},"am":{"K":[]},"Y":{"cQ":["1"]},"cU":{"by":["1"],"bL":["1"]},"es":{"ch":["1"]},"e1":{"ch":["1"]},"e5":{"eY":["1"]},"aA":{"e5":["1"],"eY":["1"]},"F":{"M":["1"]},"e6":{"cQ":["1"]},"e7":{"by":["1"],"bL":["1"]},"eq":{"cQ":["1"]},"cW":{"bL":["1"]},"ec":{"G":["1","2"],"x":["1","2"]},"ed":{"ec":["1","2"],"G":["1","2"],"x":["1","2"],"G.V":"2","G.K":"1"},"cl":{"m":["1"],"d":["1"],"d.E":"1"},"cn":{"bp":["1"],"m":["1"],"d":["1"]},"E":{"v":["1"],"m":["1"],"d":["1"]},"G":{"x":["1","2"]},"ef":{"m":["2"],"d":["2"],"d.E":"2"},"dE":{"x":["1","2"]},"bM":{"x":["1","2"]},"dA":{"ac":["1"],"m":["1"],"d":["1"],"d.E":"1","ac.E":"1"},"bp":{"m":["1"],"d":["1"]},"eo":{"bp":["1"],"m":["1"],"d":["1"]},"hj":{"G":["c","@"],"x":["c","@"],"G.V":"@","G.K":"c"},"hk":{"ac":["c"],"m":["c"],"d":["c"],"d.E":"c","ac.E":"c"},"dv":{"K":[]},"fs":{"K":[]},"v":{"m":["1"],"d":["1"]},"fQ":{"dF":[]},"eO":{"K":[]},"bu":{"K":[]},"aT":{"K":[]},"dQ":{"K":[]},"fm":{"K":[]},"dZ":{"K":[]},"fW":{"K":[]},"bs":{"K":[]},"f0":{"K":[]},"fJ":{"K":[]},"dT":{"K":[]},"hw":{"aW":[]},"eA":{"fZ":[]},"ht":{"fZ":[]},"ha":{"fZ":[]},"lS":{"v":["f"],"m":["f"],"d":["f"]},"nw":{"v":["f"],"m":["f"],"d":["f"]},"nv":{"v":["f"],"m":["f"],"d":["f"]},"lQ":{"v":["f"],"m":["f"],"d":["f"]},"nt":{"v":["f"],"m":["f"],"d":["f"]},"lR":{"v":["f"],"m":["f"],"d":["f"]},"nu":{"v":["f"],"m":["f"],"d":["f"]},"lB":{"v":["l"],"m":["l"],"d":["l"]},"lC":{"v":["l"],"m":["l"],"d":["l"]},"h3":{"t2":[]},"eb":{"bL":["1"]}}'))
A.xf(v.typeUniverse,JSON.parse('{"h4":1,"fT":1,"f8":1,"dk":1,"fY":1,"cR":1,"eE":2,"de":1,"dy":1,"cG":1,"cK":1,"bL":1,"by":1,"d_":1,"e6":1,"e7":1,"eq":1,"hc":1,"e8":1,"hn":1,"cW":1,"hv":1,"hy":2,"dE":2,"eo":1,"ez":2,"eU":1,"eX":2,"df":2,"hg":3,"er":1,"eb":1}'))
var u={S:"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\u03f6\x00\u0404\u03f4 \u03f4\u03f6\u01f6\u01f6\u03f6\u03fc\u01f4\u03ff\u03ff\u0584\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u05d4\u01f4\x00\u01f4\x00\u0504\u05c4\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u0400\x00\u0400\u0200\u03f7\u0200\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u03ff\u0200\u0200\u0200\u03f7\x00",D:";background:#fff;color:#222;border:1px solid rgba(0,0,0,0.4);border-radius:4px;box-shadow:0 2px 14px rgba(0,0,0,0.12);margin:0 auto 1.25rem;overflow:hidden;",U:"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",r:"Cannot fire new event. Controller is already firing an event",l:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",y:"Network error occurred on target endpoint context",T:"There was a problem trying to load FontManifest.json",m:"display:flex;flex-wrap:wrap;gap:0.3rem;margin-bottom:0.4rem;align-items:center;",h:"display:flex;gap:0.4rem;margin-bottom:0.45rem;",p:"display:flex;gap:0.5rem;align-items:center;margin-bottom:0.45rem;",f:"font-size:0.68rem;padding:0.2rem 0.45rem;",w:"font-size:0.72rem;opacity:0.6;width:52px;",V:"font-size:0.78rem;opacity:0.65;width:52px;",c:"padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;",v:"padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;font-size:0.78rem;padding:0.2rem 0.4rem;",N:"position:relative;width:min(620px,92%);aspect-ratio:"}
var t=(function rtii(){var s=A.aj
return{J:s("bB"),en:s("Q"),x:s("da"),A:s("bf"),ei:s("eS"),e8:s("cA"),v:s("eY<~>"),w:s("a_<c,c>"),R:s("a_<c,@>"),E:s("a_<c,f>"),M:s("bh<c>"),bR:s("f4<wE>"),Q:s("m<@>"),gT:s("zq"),U:s("bC"),C:s("K"),h4:s("lB"),gN:s("lC"),c2:s("cE"),_:s("c4"),gd:s("c5"),d:s("ay"),dY:s("dn"),b8:s("zw"),aQ:s("M<bK>"),e:s("rS"),dQ:s("lQ"),an:s("lR"),gj:s("lS"),c0:s("J"),hf:s("d<@>"),dq:s("u<zl>"),l:s("u<vH>"),V:s("u<f6>"),cd:s("u<fa>"),gb:s("u<c5>"),gp:s("u<M<c4>>"),c8:s("u<M<+(c,ay?)>>"),fG:s("u<M<~>>"),O:s("u<h>"),bA:s("u<ar>"),cR:s("u<fv>"),o:s("u<cH>"),a:s("u<t2>"),Y:s("u<x<c,@>>"),G:s("u<n>"),bl:s("u<qt>"),cO:s("u<qu>"),I:s("u<ce>"),do:s("u<+(c,dY)>"),aK:s("u<+(c,f)>"),cE:s("u<+data,event,timeStamp(v<ce>,h,aE)>"),ew:s("u<cg>"),eH:s("u<wE>"),p:s("u<zJ>"),q:s("u<qD>"),au:s("u<bL<~>>"),s:s("u<c>"),d6:s("u<dY>"),eQ:s("u<l>"),r:s("u<@>"),t:s("u<f>"),Z:s("u<f?>"),c:s("u<~()>"),bx:s("u<~(be)>"),eb:s("u<~(dr)>"),u:s("ds"),m:s("h"),L:s("ar"),aU:s("aF<@>"),B:s("zy"),ex:s("v<h>"),j:s("v<@>"),a9:s("U<f,c>"),ck:s("x<c,c>"),P:s("x<c,@>"),g6:s("x<c,f>"),f:s("x<@,@>"),cs:s("a1<c,@>"),dT:s("ca"),k:s("cI"),eB:s("aG"),bm:s("bl"),b:s("I"),K:s("n"),g5:s("cc"),f1:s("zE"),fl:s("zI"),bQ:s("+()"),e7:s("+(c,ay?)"),a6:s("+(l,l)"),F:s("fQ"),fF:s("qD"),cJ:s("bK"),gm:s("aW"),N:s("c"),aF:s("to"),dm:s("L"),eK:s("bu"),h7:s("nt"),bv:s("nu"),go:s("nv"),gc:s("nw"),ak:s("bw"),dw:s("bM<c,c>"),dD:s("fZ"),bG:s("zW"),gO:s("aY<vG>"),fd:s("aA<c>"),co:s("aA<H>"),h:s("aA<~>"),hd:s("cV"),cl:s("cj<h>"),dO:s("e9<h>"),cK:s("F<c>"),ek:s("F<H>"),eI:s("F<@>"),fJ:s("F<f>"),D:s("F<~>"),hg:s("ed<n?,n?>"),cm:s("hs<n?>"),ah:s("hu"),bO:s("bR<h>"),y:s("H"),i:s("l"),z:s("@"),bI:s("@(n)"),W:s("@(n,aW)"),S:s("f"),c3:s("cD?"),gX:s("ay?"),bH:s("M<I>?"),bX:s("h?"),g:s("v<@>?"),T:s("x<@,@>?"),X:s("n?"),ev:s("bq?"),dk:s("c?"),fQ:s("H?"),cD:s("l?"),h6:s("f?"),cg:s("uw?"),n:s("uw"),H:s("~"),ge:s("~()"),d5:s("~(n)"),da:s("~(n,aW)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.aO=J.J.prototype
B.b=J.u.prototype
B.d=J.cF.prototype
B.c=J.c6.prototype
B.a=J.bD.prototype
B.aP=J.ar.prototype
B.aQ=J.du.prototype
B.aa=A.dG.prototype
B.bG=A.dJ.prototype
B.m=A.bl.prototype
B.ad=J.fK.prototype
B.O=J.bw.prototype
B.an=new A.be(0,"detached")
B.x=new A.be(1,"resumed")
B.ao=new A.be(2,"inactive")
B.ap=new A.be(3,"hidden")
B.aq=new A.eP(0,"polite")
B.Q=new A.eP(1,"assertive")
B.R=new A.eQ(1,1)
B.ar=new A.eR(0,"dark")
B.S=new A.eR(1,"light")
B.y=new A.dc(0,"blink")
B.q=new A.dc(1,"webkit")
B.u=new A.dc(2,"firefox")
B.cB=new A.ih()
B.as=new A.ig()
B.at=new A.f8()
B.au=new A.f9()
B.T=new A.f9()
B.v=new A.lT()
B.U=new A.lU()
B.V=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.av=function() {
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
B.aA=function(getTagFallback) {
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
B.aw=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.az=function(hooks) {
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
B.ay=function(hooks) {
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
B.ax=function(hooks) {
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
B.W=function(hooks) { return hooks; }

B.e=new A.lZ()
B.h=new A.n()
B.aB=new A.fJ()
B.cC=new A.mZ()
B.i=new A.nc()
B.aC=new A.no()
B.k=new A.nB()
B.F=new A.nD()
B.aD=new A.h2()
B.X=new A.nY()
B.j=new A.oA()
B.z=new A.hw()
B.Y=new A.bY(3,"experimentalWebParagraph")
B.Z=new A.c1(0,"uninitialized")
B.aH=new A.c1(1,"initializingServices")
B.a_=new A.c1(2,"initializedServices")
B.aI=new A.c1(3,"initializingUi")
B.aJ=new A.c1(4,"initialized")
B.A=new A.aE(0)
B.a0=new A.aE(15e4)
B.aK=new A.aE(2e5)
B.a1=new A.aE(2e6)
B.aL=new A.aE(3e5)
B.aM=new A.aE(4e6)
B.aN=new A.aE(9e7)
B.a2=new A.dr(0,"pointerEvents")
B.G=new A.dr(1,"browserGestures")
B.a3=new A.m_(null)
B.aR=new A.m0(null)
B.n=new A.dw(0,"down")
B.cD=new A.m2(0,"keyboard")
B.aS=new A.az(B.n,0,0,null,!1)
B.l=new A.dw(1,"up")
B.aT=new A.dw(2,"repeat")
B.bl=s(["Georgia, serif","Times New Roman, serif","Garamond, serif","Palatino, serif","Arial, sans-serif","Helvetica, sans-serif","Verdana, sans-serif","Trebuchet MS, sans-serif","Futura, sans-serif","Optima, sans-serif","Courier New, monospace"],t.s)
B.bv=new A.cH("en",null,"US")
B.bm=s([B.bv],t.o)
B.ai=new A.R("left","left")
B.c7=new A.R("center","center")
B.aj=new A.R("right","right")
B.c9=new A.R("justify","justify")
B.bn=s([B.ai,B.c7,B.aj,B.c9],A.aj("u<+(c,c)>"))
B.aE=new A.bY(0,"auto")
B.aF=new A.bY(1,"full")
B.aG=new A.bY(2,"chromium")
B.bs=s([B.aE,B.aF,B.aG,B.Y],A.aj("u<bY>"))
B.p=s([],t.Y)
B.a4=s([],t.s)
B.bt=s([],t.t)
B.f=s([],t.r)
B.bu=s(["pointerdown","pointermove","pointerleave","pointerup","pointercancel","touchstart","touchend","touchmove","touchcancel","mousedown","mousemove","mouseleave","mouseup","wheel"],t.s)
B.a5=new A.ml(0,"modal")
B.bM={in:0,iw:1,ji:2,jw:3,mo:4,aam:5,adp:6,aue:7,ayx:8,bgm:9,bjd:10,ccq:11,cjr:12,cka:13,cmk:14,coy:15,cqu:16,drh:17,drw:18,gav:19,gfx:20,ggn:21,gti:22,guv:23,hrr:24,ibi:25,ilw:26,jeg:27,kgc:28,kgh:29,koj:30,krm:31,ktr:32,kvs:33,kwq:34,kxe:35,kzj:36,kzt:37,lii:38,lmm:39,meg:40,mst:41,mwj:42,myt:43,nad:44,ncp:45,nnx:46,nts:47,oun:48,pcr:49,pmc:50,pmu:51,ppa:52,ppr:53,pry:54,puz:55,sca:56,skk:57,tdu:58,thc:59,thx:60,tie:61,tkk:62,tlw:63,tmp:64,tne:65,tnf:66,tsf:67,uok:68,xba:69,xia:70,xkh:71,xsj:72,ybd:73,yma:74,ymt:75,yos:76,yuu:77}
B.bw=new A.a_(B.bM,["id","he","yi","jv","ro","aas","dz","ktz","nun","bcg","drl","rki","mom","cmr","xch","pij","quh","khk","prs","dev","vaj","gvr","nyc","duz","jal","opa","gal","oyb","tdf","kml","kwv","bmf","dtp","gdj","yam","tvd","dtp","dtp","raq","rmx","cir","mry","vaj","mry","xny","kdz","ngv","pij","vaj","adx","huw","phr","bfy","lcq","prt","pub","hle","oyb","dtp","tpo","oyb","ras","twm","weo","tyj","kak","prs","taj","ema","cax","acn","waw","suj","rki","lrr","mtm","zom","yug"],t.w)
B.bJ={size:0,sheet:1,pages:2}
B.bO={w:0,h:1,unit:2,label:3}
B.bD=new A.a_(B.bO,[17,23,"in","BMH fold"],A.aj("a_<c,n>"))
B.a6=new A.a_(B.bJ,["bmh_fold",B.bD,B.f],t.R)
B.bL={Abort:0,Again:1,AltLeft:2,AltRight:3,ArrowDown:4,ArrowLeft:5,ArrowRight:6,ArrowUp:7,AudioVolumeDown:8,AudioVolumeMute:9,AudioVolumeUp:10,Backquote:11,Backslash:12,Backspace:13,BracketLeft:14,BracketRight:15,BrightnessDown:16,BrightnessUp:17,BrowserBack:18,BrowserFavorites:19,BrowserForward:20,BrowserHome:21,BrowserRefresh:22,BrowserSearch:23,BrowserStop:24,CapsLock:25,Comma:26,ContextMenu:27,ControlLeft:28,ControlRight:29,Convert:30,Copy:31,Cut:32,Delete:33,Digit0:34,Digit1:35,Digit2:36,Digit3:37,Digit4:38,Digit5:39,Digit6:40,Digit7:41,Digit8:42,Digit9:43,DisplayToggleIntExt:44,Eject:45,End:46,Enter:47,Equal:48,Esc:49,Escape:50,F1:51,F10:52,F11:53,F12:54,F13:55,F14:56,F15:57,F16:58,F17:59,F18:60,F19:61,F2:62,F20:63,F21:64,F22:65,F23:66,F24:67,F3:68,F4:69,F5:70,F6:71,F7:72,F8:73,F9:74,Find:75,Fn:76,FnLock:77,GameButton1:78,GameButton10:79,GameButton11:80,GameButton12:81,GameButton13:82,GameButton14:83,GameButton15:84,GameButton16:85,GameButton2:86,GameButton3:87,GameButton4:88,GameButton5:89,GameButton6:90,GameButton7:91,GameButton8:92,GameButton9:93,GameButtonA:94,GameButtonB:95,GameButtonC:96,GameButtonLeft1:97,GameButtonLeft2:98,GameButtonMode:99,GameButtonRight1:100,GameButtonRight2:101,GameButtonSelect:102,GameButtonStart:103,GameButtonThumbLeft:104,GameButtonThumbRight:105,GameButtonX:106,GameButtonY:107,GameButtonZ:108,Help:109,Home:110,Hyper:111,Insert:112,IntlBackslash:113,IntlRo:114,IntlYen:115,KanaMode:116,KeyA:117,KeyB:118,KeyC:119,KeyD:120,KeyE:121,KeyF:122,KeyG:123,KeyH:124,KeyI:125,KeyJ:126,KeyK:127,KeyL:128,KeyM:129,KeyN:130,KeyO:131,KeyP:132,KeyQ:133,KeyR:134,KeyS:135,KeyT:136,KeyU:137,KeyV:138,KeyW:139,KeyX:140,KeyY:141,KeyZ:142,KeyboardLayoutSelect:143,Lang1:144,Lang2:145,Lang3:146,Lang4:147,Lang5:148,LaunchApp1:149,LaunchApp2:150,LaunchAssistant:151,LaunchControlPanel:152,LaunchMail:153,LaunchScreenSaver:154,MailForward:155,MailReply:156,MailSend:157,MediaFastForward:158,MediaPause:159,MediaPlay:160,MediaPlayPause:161,MediaRecord:162,MediaRewind:163,MediaSelect:164,MediaStop:165,MediaTrackNext:166,MediaTrackPrevious:167,MetaLeft:168,MetaRight:169,MicrophoneMuteToggle:170,Minus:171,NonConvert:172,NumLock:173,Numpad0:174,Numpad1:175,Numpad2:176,Numpad3:177,Numpad4:178,Numpad5:179,Numpad6:180,Numpad7:181,Numpad8:182,Numpad9:183,NumpadAdd:184,NumpadBackspace:185,NumpadClear:186,NumpadClearEntry:187,NumpadComma:188,NumpadDecimal:189,NumpadDivide:190,NumpadEnter:191,NumpadEqual:192,NumpadMemoryAdd:193,NumpadMemoryClear:194,NumpadMemoryRecall:195,NumpadMemoryStore:196,NumpadMemorySubtract:197,NumpadMultiply:198,NumpadParenLeft:199,NumpadParenRight:200,NumpadSubtract:201,Open:202,PageDown:203,PageUp:204,Paste:205,Pause:206,Period:207,Power:208,PrintScreen:209,PrivacyScreenToggle:210,Props:211,Quote:212,Resume:213,ScrollLock:214,Select:215,SelectTask:216,Semicolon:217,ShiftLeft:218,ShiftRight:219,ShowAllWindows:220,Slash:221,Sleep:222,Space:223,Super:224,Suspend:225,Tab:226,Turbo:227,Undo:228,WakeUp:229,ZoomToggle:230}
B.bx=new A.a_(B.bL,[458907,458873,458978,458982,458833,458832,458831,458834,458881,458879,458880,458805,458801,458794,458799,458800,786544,786543,786980,786986,786981,786979,786983,786977,786982,458809,458806,458853,458976,458980,458890,458876,458875,458828,458791,458782,458783,458784,458785,458786,458787,458788,458789,458790,65717,786616,458829,458792,458798,458793,458793,458810,458819,458820,458821,458856,458857,458858,458859,458860,458861,458862,458811,458863,458864,458865,458866,458867,458812,458813,458814,458815,458816,458817,458818,458878,18,19,392961,392970,392971,392972,392973,392974,392975,392976,392962,392963,392964,392965,392966,392967,392968,392969,392977,392978,392979,392980,392981,392982,392983,392984,392985,392986,392987,392988,392989,392990,392991,458869,458826,16,458825,458852,458887,458889,458888,458756,458757,458758,458759,458760,458761,458762,458763,458764,458765,458766,458767,458768,458769,458770,458771,458772,458773,458774,458775,458776,458777,458778,458779,458780,458781,787101,458896,458897,458898,458899,458900,786836,786834,786891,786847,786826,786865,787083,787081,787084,786611,786609,786608,786637,786610,786612,786819,786615,786613,786614,458979,458983,24,458797,458891,458835,458850,458841,458842,458843,458844,458845,458846,458847,458848,458849,458839,458939,458968,458969,458885,458851,458836,458840,458855,458963,458962,458961,458960,458964,458837,458934,458935,458838,458868,458830,458827,458877,458824,458807,458854,458822,23,458915,458804,21,458823,458871,786850,458803,458977,458981,787103,458808,65666,458796,17,20,458795,22,458874,65667,786994],t.E)
B.w={label:0,w:1,h:2,unit:3}
B.a7=new A.a_(B.w,["Letter \u2014 8.5\u2033\xd711\u2033",8.5,11,"in"],t.R)
B.bK={AVRInput:0,AVRPower:1,Accel:2,Accept:3,Again:4,AllCandidates:5,Alphanumeric:6,AltGraph:7,AppSwitch:8,ArrowDown:9,ArrowLeft:10,ArrowRight:11,ArrowUp:12,Attn:13,AudioBalanceLeft:14,AudioBalanceRight:15,AudioBassBoostDown:16,AudioBassBoostToggle:17,AudioBassBoostUp:18,AudioFaderFront:19,AudioFaderRear:20,AudioSurroundModeNext:21,AudioTrebleDown:22,AudioTrebleUp:23,AudioVolumeDown:24,AudioVolumeMute:25,AudioVolumeUp:26,Backspace:27,BrightnessDown:28,BrightnessUp:29,BrowserBack:30,BrowserFavorites:31,BrowserForward:32,BrowserHome:33,BrowserRefresh:34,BrowserSearch:35,BrowserStop:36,Call:37,Camera:38,CameraFocus:39,Cancel:40,CapsLock:41,ChannelDown:42,ChannelUp:43,Clear:44,Close:45,ClosedCaptionToggle:46,CodeInput:47,ColorF0Red:48,ColorF1Green:49,ColorF2Yellow:50,ColorF3Blue:51,ColorF4Grey:52,ColorF5Brown:53,Compose:54,ContextMenu:55,Convert:56,Copy:57,CrSel:58,Cut:59,DVR:60,Delete:61,Dimmer:62,DisplaySwap:63,Eisu:64,Eject:65,End:66,EndCall:67,Enter:68,EraseEof:69,Esc:70,Escape:71,ExSel:72,Execute:73,Exit:74,F1:75,F10:76,F11:77,F12:78,F13:79,F14:80,F15:81,F16:82,F17:83,F18:84,F19:85,F2:86,F20:87,F21:88,F22:89,F23:90,F24:91,F3:92,F4:93,F5:94,F6:95,F7:96,F8:97,F9:98,FavoriteClear0:99,FavoriteClear1:100,FavoriteClear2:101,FavoriteClear3:102,FavoriteRecall0:103,FavoriteRecall1:104,FavoriteRecall2:105,FavoriteRecall3:106,FavoriteStore0:107,FavoriteStore1:108,FavoriteStore2:109,FavoriteStore3:110,FinalMode:111,Find:112,Fn:113,FnLock:114,GoBack:115,GoHome:116,GroupFirst:117,GroupLast:118,GroupNext:119,GroupPrevious:120,Guide:121,GuideNextDay:122,GuidePreviousDay:123,HangulMode:124,HanjaMode:125,Hankaku:126,HeadsetHook:127,Help:128,Hibernate:129,Hiragana:130,HiraganaKatakana:131,Home:132,Hyper:133,Info:134,Insert:135,InstantReplay:136,JunjaMode:137,KanaMode:138,KanjiMode:139,Katakana:140,Key11:141,Key12:142,LastNumberRedial:143,LaunchApplication1:144,LaunchApplication2:145,LaunchAssistant:146,LaunchCalendar:147,LaunchContacts:148,LaunchControlPanel:149,LaunchMail:150,LaunchMediaPlayer:151,LaunchMusicPlayer:152,LaunchPhone:153,LaunchScreenSaver:154,LaunchSpreadsheet:155,LaunchWebBrowser:156,LaunchWebCam:157,LaunchWordProcessor:158,Link:159,ListProgram:160,LiveContent:161,Lock:162,LogOff:163,MailForward:164,MailReply:165,MailSend:166,MannerMode:167,MediaApps:168,MediaAudioTrack:169,MediaClose:170,MediaFastForward:171,MediaLast:172,MediaPause:173,MediaPlay:174,MediaPlayPause:175,MediaRecord:176,MediaRewind:177,MediaSkip:178,MediaSkipBackward:179,MediaSkipForward:180,MediaStepBackward:181,MediaStepForward:182,MediaStop:183,MediaTopMenu:184,MediaTrackNext:185,MediaTrackPrevious:186,MicrophoneToggle:187,MicrophoneVolumeDown:188,MicrophoneVolumeMute:189,MicrophoneVolumeUp:190,ModeChange:191,NavigateIn:192,NavigateNext:193,NavigateOut:194,NavigatePrevious:195,New:196,NextCandidate:197,NextFavoriteChannel:198,NextUserProfile:199,NonConvert:200,Notification:201,NumLock:202,OnDemand:203,Open:204,PageDown:205,PageUp:206,Pairing:207,Paste:208,Pause:209,PinPDown:210,PinPMove:211,PinPToggle:212,PinPUp:213,Play:214,PlaySpeedDown:215,PlaySpeedReset:216,PlaySpeedUp:217,Power:218,PowerOff:219,PreviousCandidate:220,Print:221,PrintScreen:222,Process:223,Props:224,RandomToggle:225,RcLowBattery:226,RecordSpeedNext:227,Redo:228,RfBypass:229,Romaji:230,STBInput:231,STBPower:232,Save:233,ScanChannelsToggle:234,ScreenModeNext:235,ScrollLock:236,Select:237,Settings:238,ShiftLevel5:239,SingleCandidate:240,Soft1:241,Soft2:242,Soft3:243,Soft4:244,Soft5:245,Soft6:246,Soft7:247,Soft8:248,SpeechCorrectionList:249,SpeechInputToggle:250,SpellCheck:251,SplitScreenToggle:252,Standby:253,Subtitle:254,Super:255,Symbol:256,SymbolLock:257,TV:258,TV3DMode:259,TVAntennaCable:260,TVAudioDescription:261,TVAudioDescriptionMixDown:262,TVAudioDescriptionMixUp:263,TVContentsMenu:264,TVDataService:265,TVInput:266,TVInputComponent1:267,TVInputComponent2:268,TVInputComposite1:269,TVInputComposite2:270,TVInputHDMI1:271,TVInputHDMI2:272,TVInputHDMI3:273,TVInputHDMI4:274,TVInputVGA1:275,TVMediaContext:276,TVNetwork:277,TVNumberEntry:278,TVPower:279,TVRadioService:280,TVSatellite:281,TVSatelliteBS:282,TVSatelliteCS:283,TVSatelliteToggle:284,TVTerrestrialAnalog:285,TVTerrestrialDigital:286,TVTimer:287,Tab:288,Teletext:289,Undo:290,Unidentified:291,VideoModeNext:292,VoiceDial:293,WakeUp:294,Wink:295,Zenkaku:296,ZenkakuHankaku:297,ZoomIn:298,ZoomOut:299,ZoomToggle:300}
B.bC=new A.a_(B.bK,[4294970632,4294970633,4294967553,4294968577,4294968578,4294969089,4294969090,4294967555,4294971393,4294968065,4294968066,4294968067,4294968068,4294968579,4294970625,4294970626,4294970627,4294970882,4294970628,4294970629,4294970630,4294970631,4294970884,4294970885,4294969871,4294969873,4294969872,4294967304,4294968833,4294968834,4294970369,4294970370,4294970371,4294970372,4294970373,4294970374,4294970375,4294971394,4294968835,4294971395,4294968580,4294967556,4294970634,4294970635,4294968321,4294969857,4294970642,4294969091,4294970636,4294970637,4294970638,4294970639,4294970640,4294970641,4294969092,4294968581,4294969093,4294968322,4294968323,4294968324,4294970703,4294967423,4294970643,4294970644,4294969108,4294968836,4294968069,4294971396,4294967309,4294968325,4294967323,4294967323,4294968326,4294968582,4294970645,4294969345,4294969354,4294969355,4294969356,4294969357,4294969358,4294969359,4294969360,4294969361,4294969362,4294969363,4294969346,4294969364,4294969365,4294969366,4294969367,4294969368,4294969347,4294969348,4294969349,4294969350,4294969351,4294969352,4294969353,4294970646,4294970647,4294970648,4294970649,4294970650,4294970651,4294970652,4294970653,4294970654,4294970655,4294970656,4294970657,4294969094,4294968583,4294967558,4294967559,4294971397,4294971398,4294969095,4294969096,4294969097,4294969098,4294970658,4294970659,4294970660,4294969105,4294969106,4294969109,4294971399,4294968584,4294968841,4294969110,4294969111,4294968070,4294967560,4294970661,4294968327,4294970662,4294969107,4294969112,4294969113,4294969114,4294971905,4294971906,4294971400,4294970118,4294970113,4294970126,4294970114,4294970124,4294970127,4294970115,4294970116,4294970117,4294970125,4294970119,4294970120,4294970121,4294970122,4294970123,4294970663,4294970664,4294970665,4294970666,4294968837,4294969858,4294969859,4294969860,4294971402,4294970667,4294970704,4294970715,4294970668,4294970669,4294970670,4294970671,4294969861,4294970672,4294970673,4294970674,4294970705,4294970706,4294970707,4294970708,4294969863,4294970709,4294969864,4294969865,4294970886,4294970887,4294970889,4294970888,4294969099,4294970710,4294970711,4294970712,4294970713,4294969866,4294969100,4294970675,4294970676,4294969101,4294971401,4294967562,4294970677,4294969867,4294968071,4294968072,4294970714,4294968328,4294968585,4294970678,4294970679,4294970680,4294970681,4294968586,4294970682,4294970683,4294970684,4294968838,4294968839,4294969102,4294969868,4294968840,4294969103,4294968587,4294970685,4294970686,4294970687,4294968329,4294970688,4294969115,4294970693,4294970694,4294969869,4294970689,4294970690,4294967564,4294968588,4294970691,4294967569,4294969104,4294969601,4294969602,4294969603,4294969604,4294969605,4294969606,4294969607,4294969608,4294971137,4294971138,4294969870,4294970692,4294968842,4294970695,4294967566,4294967567,4294967568,4294970697,4294971649,4294971650,4294971651,4294971652,4294971653,4294971654,4294971655,4294970698,4294971656,4294971657,4294971658,4294971659,4294971660,4294971661,4294971662,4294971663,4294971664,4294971665,4294971666,4294971667,4294970699,4294971668,4294971669,4294971670,4294971671,4294971672,4294971673,4294971674,4294971675,4294967305,4294970696,4294968330,4294967297,4294970700,4294971403,4294968843,4294970701,4294969116,4294969117,4294968589,4294968590,4294970702],t.E)
B.ab={}
B.bE=new A.a_(B.ab,[],t.w)
B.B=new A.a_(B.ab,[],t.R)
B.b6=s([42,null,null,8589935146],t.Z)
B.b7=s([43,null,null,8589935147],t.Z)
B.b8=s([45,null,null,8589935149],t.Z)
B.b9=s([46,null,null,8589935150],t.Z)
B.ba=s([47,null,null,8589935151],t.Z)
B.bb=s([48,null,null,8589935152],t.Z)
B.bc=s([49,null,null,8589935153],t.Z)
B.bd=s([50,null,null,8589935154],t.Z)
B.be=s([51,null,null,8589935155],t.Z)
B.bf=s([52,null,null,8589935156],t.Z)
B.bg=s([53,null,null,8589935157],t.Z)
B.bh=s([54,null,null,8589935158],t.Z)
B.bi=s([55,null,null,8589935159],t.Z)
B.bj=s([56,null,null,8589935160],t.Z)
B.bk=s([57,null,null,8589935161],t.Z)
B.bo=s([8589934852,8589934852,8589934853,null],t.Z)
B.aW=s([4294967555,null,4294967555,null],t.Z)
B.aX=s([4294968065,null,null,8589935154],t.Z)
B.aY=s([4294968066,null,null,8589935156],t.Z)
B.aZ=s([4294968067,null,null,8589935158],t.Z)
B.b_=s([4294968068,null,null,8589935160],t.Z)
B.b4=s([4294968321,null,null,8589935157],t.Z)
B.bp=s([8589934848,8589934848,8589934849,null],t.Z)
B.aV=s([4294967423,null,null,8589935150],t.Z)
B.b0=s([4294968069,null,null,8589935153],t.Z)
B.aU=s([4294967309,null,null,8589935117],t.Z)
B.b1=s([4294968070,null,null,8589935159],t.Z)
B.b5=s([4294968327,null,null,8589935152],t.Z)
B.bq=s([8589934854,8589934854,8589934855,null],t.Z)
B.b2=s([4294968071,null,null,8589935155],t.Z)
B.b3=s([4294968072,null,null,8589935161],t.Z)
B.br=s([8589934850,8589934850,8589934851,null],t.Z)
B.a8=new A.dp(["*",B.b6,"+",B.b7,"-",B.b8,".",B.b9,"/",B.ba,"0",B.bb,"1",B.bc,"2",B.bd,"3",B.be,"4",B.bf,"5",B.bg,"6",B.bh,"7",B.bi,"8",B.bj,"9",B.bk,"Alt",B.bo,"AltGraph",B.aW,"ArrowDown",B.aX,"ArrowLeft",B.aY,"ArrowRight",B.aZ,"ArrowUp",B.b_,"Clear",B.b4,"Control",B.bp,"Delete",B.aV,"End",B.b0,"Enter",B.aU,"Home",B.b1,"Insert",B.b5,"Meta",B.bq,"PageDown",B.b2,"PageUp",B.b3,"Shift",B.br],A.aj("dp<c,v<f?>>"))
B.bP={bmh_fold:0,letter:1,tabloid:2,legal:3,square:4}
B.bB=new A.a_(B.w,["BMH fold \u2014 17\u2033\xd723\u2033",17,23,"in"],t.R)
B.bz=new A.a_(B.w,["Tabloid \u2014 11\u2033\xd717\u2033",11,17,"in"],t.R)
B.bA=new A.a_(B.w,["Legal \u2014 8.5\u2033\xd714\u2033",8.5,14,"in"],t.R)
B.by=new A.a_(B.w,["Square \u2014 7.6\u2033",7.6,7.6,"in"],t.R)
B.C=new A.a_(B.bP,[B.bB,B.a7,B.bz,B.bA,B.by],A.aj("a_<c,x<c,@>>"))
B.bN={KeyA:0,KeyB:1,KeyC:2,KeyD:3,KeyE:4,KeyF:5,KeyG:6,KeyH:7,KeyI:8,KeyJ:9,KeyK:10,KeyL:11,KeyM:12,KeyN:13,KeyO:14,KeyP:15,KeyQ:16,KeyR:17,KeyS:18,KeyT:19,KeyU:20,KeyV:21,KeyW:22,KeyX:23,KeyY:24,KeyZ:25,Digit1:26,Digit2:27,Digit3:28,Digit4:29,Digit5:30,Digit6:31,Digit7:32,Digit8:33,Digit9:34,Digit0:35,Minus:36,Equal:37,BracketLeft:38,BracketRight:39,Backslash:40,Semicolon:41,Quote:42,Backquote:43,Comma:44,Period:45,Slash:46}
B.a9=new A.a_(B.bN,["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z","1","2","3","4","5","6","7","8","9","0","-","=","[","]","\\",";","'","`",",",".","/"],t.w)
B.bQ={BU:0,DD:1,FX:2,TP:3,YD:4,ZR:5}
B.bF=new A.a_(B.bQ,["MM","DE","FR","TL","YE","CD"],t.w)
B.o=new A.bm(0,"iOs")
B.H=new A.bm(1,"android")
B.D=new A.bm(2,"linux")
B.I=new A.bm(3,"windows")
B.r=new A.bm(4,"macOs")
B.ac=new A.bm(5,"unknown")
B.ae=new A.bn(0,"cancel")
B.J=new A.bn(1,"add")
B.bU=new A.bn(2,"remove")
B.t=new A.bn(3,"hover")
B.bV=new A.bn(4,"down")
B.E=new A.bn(5,"move")
B.af=new A.bn(6,"up")
B.K=new A.bJ(0,"touch")
B.L=new A.bJ(1,"mouse")
B.ag=new A.bJ(2,"stylus")
B.bW=new A.bJ(3,"invertedStylus")
B.M=new A.bJ(4,"trackpad")
B.ah=new A.bJ(5,"unknown")
B.N=new A.dP(0,"none")
B.bX=new A.dP(1,"scroll")
B.bY=new A.dP(3,"scale")
B.bZ=new A.R("Send back",-1)
B.c_=new A.R("\u21f9 horizontal","distX")
B.c0=new A.R("\u21f5 vertical","distY")
B.c1=new A.R("h-center","centerX")
B.c2=new A.R("PNG","png")
B.c3=new A.R("Pages",!1)
B.c4=new A.R("SVG","svg")
B.c5=new A.R("\u25b6",1)
B.c6=new A.R("bottom","bottom")
B.c8=new A.R("Fold (sheets)",!0)
B.ca=new A.R("v-center","middleY")
B.cb=new A.R("\u25c0",-1)
B.cc=new A.R("top","top")
B.cd=new A.R("Bring forward",1)
B.ce=new A.cq("w","w",8.5)
B.cf=new A.cq("h","h",11)
B.ak=new A.dq([B.r,B.D,B.I],A.aj("dq<bm>"))
B.bT={http:0,https:1,mailto:2,tel:3}
B.cg=new A.bh(B.bT,4,t.M)
B.bR={amp:0,lt:1,gt:2,quot:3,apos:4}
B.ch=new A.bh(B.bR,5,t.M)
B.bH={"canvaskit.js":0}
B.ci=new A.bh(B.bH,1,t.M)
B.bS={click:0,keyup:1,keydown:2,mouseup:3,mousedown:4,pointerdown:5,pointerup:6}
B.cj=new A.bh(B.bS,7,t.M)
B.bI={click:0,touchstart:1,touchend:2,pointerdown:3,pointermove:4,pointerup:5}
B.ck=new A.bh(B.bI,6,t.M)
B.cl=A.aR("bf")
B.cm=A.aR("eS")
B.cn=A.aR("lB")
B.co=A.aR("lC")
B.cp=A.aR("lQ")
B.cq=A.aR("lR")
B.cr=A.aR("lS")
B.cs=A.aR("h")
B.ct=A.aR("n")
B.cu=A.aR("nt")
B.cv=A.aR("nu")
B.cw=A.aR("nv")
B.cx=A.aR("nw")
B.P=new A.nC(!1)
B.cy=new A.e_(0,"undefined")
B.al=new A.e_(1,"forward")
B.cz=new A.e_(2,"backward")
B.cA=new A.h1(0,"unfocused")
B.am=new A.h1(1,"focused")})();(function staticFields(){$.p2=null
$.aw=A.e4("canvasKit")
$.vy=A.e4("_instance")
$.vA=A.y(t.N,A.aj("M<zv>"))
$.rG=!1
$.tZ=null
$.p1=null
$.uq=0
$.bU=A.e([],t.c)
$.eF=B.Z
$.hF=null
$.qo=null
$.rN=!1
$.tV=null
$.tF=0
$.fP=null
$.a5=null
$.ti=null
$.u7=1
$.pC=null
$.og=null
$.cs=A.e([],t.G)
$.t7=null
$.rE=null
$.rD=null
$.uu=null
$.uj=null
$.uy=null
$.pI=null
$.pX=null
$.r4=null
$.oz=A.e([],A.aj("u<v<n>?>"))
$.d2=null
$.eG=null
$.eH=null
$.qX=!1
$.A=B.j
$.tt=""
$.tu=null
$.u2=A.y(t.N,A.aj("M<bK>(c,x<c,c>)"))
$.tn=null
$.C=null
$.qv=A.e([],t.Y)
$.qz=A.e([],t.s)
$.qx=!1
$.cN=""
$.dM="image"
$.qy=null
$.qw=!1})();(function lazyInitializers(){var s=hunkHelpers.lazy,r=hunkHelpers.lazyFinal
s($,"At","vk",()=>{var q=A.aQ().b
q=q==null?null:A.bb(q,"fontFallbackBaseUrl")
return(q==null?"https://fonts.gstatic.com/s/":q)+"roboto/v32/KFOmCnqEu92Fr1Me4GZLCzYlKw.woff2"})
r($,"zs","aS",()=>{var q,p=A.bb(A.bb(A.q8(),"window"),"screen")
p=p==null?null:A.bb(p,"width")
if(p==null)p=0
q=A.bb(A.bb(A.q8(),"window"),"screen")
q=q==null?null:A.bb(q,"height")
A.wH(p,q==null?0:q)
return new A.fa()})
r($,"zp","rc",()=>A.wm(A.ab(["preventScroll",!0],t.N,t.y)))
r($,"Av","vm",()=>{var q=A.bb(A.bb(A.q8(),"window"),"trustedTypes")
q.toString
return A.xK(q,"createPolicy","flutter-engine",{createScriptURL:A.a0(new A.pB())})})
r($,"A6","rg",()=>8589934852)
r($,"A7","v5",()=>8589934853)
r($,"A8","rh",()=>8589934848)
r($,"A9","v6",()=>8589934849)
r($,"Ad","rj",()=>8589934850)
r($,"Ae","v9",()=>8589934851)
r($,"Ab","ri",()=>8589934854)
r($,"Ac","v8",()=>8589934855)
r($,"Ai","vd",()=>458978)
r($,"Aj","ve",()=>458982)
r($,"Az","rn",()=>458976)
r($,"AA","ro",()=>458980)
r($,"Am","vf",()=>458977)
r($,"An","vg",()=>458981)
r($,"Ak","rk",()=>458979)
r($,"Al","rl",()=>458983)
r($,"A5","v4",()=>A.e([$.rk(),$.rl()],t.t))
r($,"Aa","v7",()=>A.ab([$.rg(),new A.pp(),$.v5(),new A.pq(),$.rh(),new A.pr(),$.v6(),new A.ps(),$.rj(),new A.pt(),$.v9(),new A.pu(),$.ri(),new A.pv(),$.v8(),new A.pw()],t.S,A.aj("H(b4)")))
r($,"AC","rp",()=>new A.fw(A.y(t.N,A.aj("co"))))
r($,"zt","ak",()=>A.vP())
r($,"zF","uM",()=>new A.n6())
r($,"zG","uN",()=>new A.eW())
r($,"zH","bd",()=>new A.oc(A.y(t.S,A.aj("cY"))))
r($,"As","eM",()=>{A.r1()
A.r1()
A.r1()
return new A.ik(new A.iv(),A.y(t.S,A.aj("cT")))})
r($,"AF","rq",()=>{var q=new A.fl()
q.hc()
return q})
s($,"AE","b0",()=>A.vK(A.bb(A.bb(A.q8(),"window"),"console")))
s($,"zo","uG",()=>{var q=$.aS(),p=A.dU(!1,t.i)
p=new A.f5(q,q.gjT(),p)
p.eA()
return p})
r($,"A4","q9",()=>new A.pm().$0())
r($,"zn","uF",()=>A.ut("_$dart_dartClosure"))
r($,"zm","eL",()=>A.ut("_$dart_dartClosure_dartJSInterop"))
r($,"AD","vn",()=>B.j.fz(new A.q3()))
r($,"Au","vl",()=>A.e([new J.fp()],A.aj("u<dS>")))
r($,"zM","uP",()=>A.bv(A.ns({
toString:function(){return"$receiver$"}})))
r($,"zN","uQ",()=>A.bv(A.ns({$method$:null,
toString:function(){return"$receiver$"}})))
r($,"zO","uR",()=>A.bv(A.ns(null)))
r($,"zP","uS",()=>A.bv(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(q){return q.message}}()))
r($,"zS","uV",()=>A.bv(A.ns(void 0)))
r($,"zT","uW",()=>A.bv(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(q){return q.message}}()))
r($,"zR","uU",()=>A.bv(A.tq(null)))
r($,"zQ","uT",()=>A.bv(function(){try{null.$method$}catch(q){return q.message}}()))
r($,"zV","uY",()=>A.bv(A.tq(void 0)))
r($,"zU","uX",()=>A.bv(function(){try{(void 0).$method$}catch(q){return q.message}}()))
r($,"Aq","vj",()=>A.wK(254))
r($,"Af","va",()=>97)
r($,"Ao","vh",()=>65)
r($,"Ag","vb",()=>122)
r($,"Ap","vi",()=>90)
r($,"Ah","vc",()=>48)
r($,"zX","rf",()=>A.wR())
r($,"zx","rd",()=>$.vn())
r($,"A2","v3",()=>A.wk(4096))
r($,"A0","v1",()=>new A.oS().$0())
r($,"A1","v2",()=>new A.oR().$0())
r($,"zY","uZ",()=>A.wi(A.u0(A.e([-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-1,-2,-2,-2,-2,-2,62,-2,62,-2,63,52,53,54,55,56,57,58,59,60,61,-2,-2,-2,-1,-2,-2,-2,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,-2,-2,-2,-2,63,-2,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,-2,-2,-2,-2,-2],t.t))))
r($,"zZ","v_",()=>A.X("^[\\-\\.0-9A-Z_a-z~]*$",!0))
r($,"A_","v0",()=>typeof URLSearchParams=="function")
r($,"A3","hM",()=>A.eK(B.ct))
r($,"zr","uH",()=>J.vo(B.bG.gaO(A.wj(A.u0(A.e([1],t.t)))),0,null).getInt8(0)===1?B.T:B.au)
r($,"Ax","rm",()=>new A.it(A.y(t.N,A.aj("ci"))))
r($,"zk","uE",()=>new A.ii())
s($,"Aw","S",()=>$.uE())
r($,"zK","uO",()=>new A.nd(A.y(A.aj("tp"),t.z)))
r($,"AB","hN",()=>$.uO())
r($,"zz","re",()=>new A.mk(A.e([],A.aj("u<dD>")),A.dU(!1,A.aj("dD"))))
r($,"Ar","d9",()=>new A.n8(A.wM(),"api"))
r($,"zu","uI",()=>A.X("&([a-zA-Z][a-zA-Z0-9]+);",!0))
r($,"zC","uK",()=>A.X("<(p|div|br|hr|b|strong|i|em|u|s|ul|ol|li|h[1-6]|blockquote|a|span|img|pre|code|sub|sup|font)[\\s>/]",!0))
r($,"zB","uJ",()=>A.X("</?(?:u|sub|sup|small|mark|span|abbr|kbd|samp|var|time|bdi|bdo|data|wbr)(?:\\s[^>]*)?>",!0))
r($,"zD","uL",()=>A.X("^([a-zA-Z][a-zA-Z0-9+.-]*):",!0))})();(function nativeSupport(){!function(){var s=function(a){var m={}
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
hunkHelpers.setOrUpdateInterceptorsByTag({SharedArrayBuffer:A.cJ,ArrayBuffer:A.cI,ArrayBufferView:A.dI,DataView:A.dG,Float32Array:A.fx,Float64Array:A.fy,Int16Array:A.fz,Int32Array:A.fA,Int8Array:A.fB,Uint16Array:A.dJ,Uint32Array:A.fC,Uint8ClampedArray:A.dK,CanvasPixelArray:A.dK,Uint8Array:A.bl})
hunkHelpers.setOrUpdateLeafTags({SharedArrayBuffer:true,ArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.cK.$nativeSuperclassTag="ArrayBufferView"
A.eh.$nativeSuperclassTag="ArrayBufferView"
A.ei.$nativeSuperclassTag="ArrayBufferView"
A.dH.$nativeSuperclassTag="ArrayBufferView"
A.ej.$nativeSuperclassTag="ArrayBufferView"
A.ek.$nativeSuperclassTag="ArrayBufferView"
A.aG.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$0=function(){return this()}
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$1$1=function(a){return this(a)}
Function.prototype.$2$0=function(){return this()}
Function.prototype.$1$0=function(){return this()}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.pZ
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()