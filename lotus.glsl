// :: shared
uniform float playhead;
// The first three seconds belong to the butterfly's spiral of pixie dust.
#define time (playhead - 3.0)
uniform vec2 resolution;
const float PI=3.14159265359;
const float TAU=6.28318530718;
float sat(float x){return clamp(x,0.,1.);}
float ease(float a,float b,float x){return smoothstep(a,b,x);}
float hash(float x){return fract(sin(x*13.761+8.142)*4375.327);}
mat2 turn(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
float closeup(){return ease(6.25,9.45,time)*(1.-ease(10.12,13.7,time));}
float zoom(){return 1.+1.75*closeup();}
float bloom(){return ease(1.67,5.95,time);}
vec2 arc(vec2 a,vec2 b,vec2 c,vec2 d,float t){
    return mix(mix(mix(a,b,t),mix(b,c,t),t),mix(mix(b,c,t),mix(c,d,t),t),t);
}
vec2 butterfly(float t) {
    float k=max(t,0.);
    float age=max(0.,t+3.);
    float b=ease(2.68,6.8,k);
    float c=ease(6.8,10.45,k);
    float d=ease(10.45,15.14,k);
    vec2 p;
    if(age<1.35) {
        p=arc(vec2(-1.02,.2),vec2(-.78,-.50),vec2(.50,-.76),vec2(.55,-.30),age/1.35);
    } else if(age<2.44) {
        p=arc(vec2(.55,-.30),vec2(.59,.07),vec2(-.59,-.24),vec2(-.56,.124),(age-1.35)/1.09);
    } else if(age<3.57) {
        p=arc(vec2(-.56,.124),vec2(-.53,.52),vec2(.43,.18),vec2(.462,.477),(age-2.44)/1.13);
    } else if(age<4.44) {
        p=arc(vec2(.462,.477),vec2(.49,.71),vec2(-.01,.68),vec2(.045,.704),(age-3.57)/.87);
    } else {
        p=arc(vec2(.045,.704),vec2(.10,.73),vec2(.81,.71),vec2(.844,.40),ease(4.44,5.68,age));
    }
    p=mix(p,vec2(-1.68,.86),b);
    p.y+=.161*sin(PI*b);
    p=mix(p,vec2(-1.55,.20),c);
    p=mix(p,vec2(.89,.59),d);
    p.y+=.295*sin(PI*d)+.09*sin(4.*PI*d);
    p+=vec2(.044*sin(2.22*t+.3),.035*cos(3.15*t-.4)+.017*sin(t*6.9));
    return p;
}
// :: flowerVertex
out vec3 world;
out vec2 uv;
flat out int item;
flat out float seed;
uniform int part;
uniform int columns;
const int count[4]=int[4](10,9,8,7);
const float radii[4]=float[4](1.075,.935,.732,.515);
const float heights[4]=float[4](.065,.263,.415,.55);
const float widths[4]=float[4](.34,.335,.29,.252);
const float offset[4]=float[4](.16,.49,.05,.43);
void main(){
    int id=gl_InstanceID;
    float n=float(id)+float(part)*39.;
    seed=hash(n+54.);
    float r1=hash(n+1.), r2=hash(n+2.), r3=hash(n+3.);
    float u=float(gl_VertexID%columns)/float(columns-1);
    float v=float(gl_VertexID/columns)/float(columns-1);
    float s=u*2.-1.;
    uv=vec2(s,v);
    float phase=closeup();
    float yaw=-1.42+min(time,13.85)*.208+ease(1.,5.9,time)*.67
              -ease(5.,8.3,time)*.42+.073*sin(time*.85);
    float pitch=.327+.093*ease(2.,5.,time)+.416*phase+.022*cos(time*.90);
    float grow=1.;
    float spin=TAU*seed;
    vec3 p;
    item=part;
    if(part<4){
        float ring=float(part);
        float a=(float(id)+offset[part]+.12*(r1-.5))*TAU/float(count[part]);
        float opening=ease(1.67+.53*ring+.33*r2, 3.79+.63*ring+.32*r1, time);
        float len=radii[part]*(.925+.113*r2);
        float h=heights[part]+.105*(r3-.46);
        float width=widths[part]*(.92+.13*seed);
        float curve=sin(PI*v);
        float wave=sin(spin+time*1.18)*.012;
        float side=s*width*pow(max(0.,sin(PI*pow(v,.972))),.689)*(1.08-.16*v);
        side*=mix(.402,1.,opening);
        float radius=.078+len*(v+.025*curve);
        float rise= .015+ring*.022+h*(v-.206*curve)
                +(.088+.073*r1)*pow(v,6.)-.079*curve+wave*v*v;
        // A shallow cup, turned-back tips, and a fine crease along each midrib.
        float curl=(.16+.049*r1)*curve*(s*s-.12)
                +.012*curve*cos(10.*s+v*3.+spin)+.016*curve*abs(s)
                +.024*pow(v,3.)*sin(PI*s)*sin(spin);
        float tilt=.15+.22*ring;
        radius-=curl*sin(tilt);
        rise+=curl*cos(tilt);
        float bud=.01+(.278-ring*.049)*pow(max(curve,0.),.79)*(1.236-.483*v)+v*.013;
        radius=mix(bud,radius,opening);
        rise=mix(v*(1.04-.049*ring),rise,opening);
        a+=.13*(seed-.5)*v+.081*curve*sin(spin);
        p=vec3(sin(a)*radius+cos(a)*side,rise,cos(a)*radius-sin(a)*side);
    } else if(part==4){
        // Golden, curving filaments with an elliptical anther at each tip.
        float a=float(id)*2.399963;
        float l=fract(float(id)*.61803+seed*.13);
        float k=min(1.,v/.81);
        float r=mix(.054,.112,r1)+(.062+.135*l)*k*k;
        float head=sin(PI*sat((v-.81)/.19));
        float thick=.0035+.0075*max(head,0.);
        float y=.133+(.296+.086*r2-.066*l)*k+.041*sat((v-.81)/.19);
        p=vec3(r*sin(a)+thick*sin(u*TAU),y,r*cos(a)+thick*cos(u*TAU));
    } else {
        float r=.116*pow(max(.00001,sin(v*PI)),.46);
        p=vec3(r*sin(TAU*u),.326+v*.158,r*cos(TAU*u));
    }
    if(part>=4) p*=ease(3.55,5.3,time);
    p*=grow;
    p.xz=turn(yaw)*p.xz;
    world=p;
    vec2 yz=turn(pitch)*p.yz;
    float perspective=5.8/(5.8-yz.y);
    vec2 projected=vec2(p.x,yz.x)*perspective;
    projected.y-=mix(.45,.208,bloom());
    projected.y-=phase*.088;
    projected.x+=phase*(.098*sin((time-9.83)*.87));
    projected*=zoom();
    if(part>=4 && time<3.55)projected=vec2(4.);
    gl_Position=vec4(projected*vec2(.8,1.),-yz.y*.44,1.);
}
// :: flowerFragment
in vec3 world;
in vec2 uv;
flat in int item;
flat in float seed;
out vec4 result;
void main(){
    vec3 normal=normalize(cross(dFdx(world),dFdy(world)));
    vec3 light=normalize(vec3(-.52,.97,.36));
    float diffuse=dot(normal,light);
    float t=uv.y, s=uv.x;
    // The deposit front follows the butterfly from the base to the apex.
    // Leave the mesh invisible until the earliest particles reach that spot.
    float h=clamp((gl_FragCoord.y/resolution.y*2.-.55)/1.025,0.,1.);
    float grain=fract(52.982*fract(dot(floor(gl_FragCoord.xy*960./resolution.x),vec2(.06711,.00584))));
    float deposited=playhead-(1.03+3.32*h+.087*sin(uv.x*3.+seed*30.));
    if(playhead<4.85 && deposited < (grain-.5)*.62) discard;
    if(item>=4){
        float spark=smoothstep(.803,.86,t);
        vec3 gold=mix(vec3(1.,.39,.047),vec3(1.,.925,.44),.32+.55*seed+.13*diffuse);
        if(item==5){
           float pores=sin(world.x*194.)*sin(world.z*188.);
           gold=mix(vec3(.74,.25,.015),vec3(1.,.89,.26),.4+.46*diffuse+.24*pores);
        }else{
           gold*=.51+.4*t+.27*spark;
           gold+=vec3(.23,.13,.1)*spark;
        }
        result=vec4(gold, .96);
        return;
    }
    float edge=abs(s);
    float tip=pow(t,3.8);
    float along=s*(1.6-.39*t)+seed*19.;
    float vein= .038*sin(along*30.+.66*sin(t*7.+seed*3.))+.014*sin(along*95.);
    float rib=exp(-abs(s)*48.);
    float lit=.54+.44*diffuse;
    float y=world.y;
    float rim=pow(edge,4.3);
    float strength=-.44+.8*pow(t,.93)+lit*.23+.108*seed+.415*rim+vein*.53+.04*rib;
    strength+=.118*cos(4.*s+1.5*seed+5.*t)+.14*s;
    strength+=.135*pow(abs(s),1.5)+.108*float(item)*.23;
    strength-=.044*pow(1.-edge,1.8)+.06*cos(t*7.+s*1.6+seed);
    strength+=.10*ease(.28,.74,y);
    vec3 deep=vec3(.086,.002,.069);
    vec3 pink=mix(vec3(.758,.038,.261),vec3(.98,.103,.372),seed);
    vec3 lightPink=vec3(1.,.603,.723);
    vec3 color=mix(deep,pink,ease(.014,.51,strength));
    color=mix(color,lightPink,ease(.33,.71,strength));
    color=mix(color,vec3(1.,.924,.886),ease(.575,.906,strength));
    color=mix(color,vec3(.98,.111,.389),.092*tip);
    float contour=ease(.87,1.,edge);
    color+=vec3( .32,.32,.32)*(contour+.45*exp(-abs(s)*75.)*t);
    color*=.43+.57*ease(.22,.82,t);
    color*=.89+.12*diffuse;
    color+=vec3(.26,.098,.024)*exp(-length(world-vec3(0.,.36,0.))*3.5);
    float gleam=1.-ease(.015,.41,abs(deposited));
    color=mix(color,vec3(1.,.72,.23),gleam*.70);
    result=vec4(color,.08+.115*floor(seed*5.99));
}
// :: screenVertex
out vec2 tex;
void main(){
    tex=vec2((gl_VertexID<<1)&2,gl_VertexID&2);
    gl_Position=vec4(tex*2.-1.,0.,1.);
}
// :: screenFragment
in vec2 tex;
out vec4 result;
uniform sampler2D scene;
uniform sampler2D words;
uniform sampler2D wing;
float noise(vec2 x){return fract(52.982*fract(dot(floor(x),vec2(.06711056,.00583715))));}
float lettering(vec2 pixel,float row,float size){
    vec2 st=pixel/vec2(size,size*1.75);
    float line=floor(st.y);
    float start=floor(hash(line+14.)*80.);
    float len=5.;
    if(row==1.)len=6.;
    if(row==2.)len=4.;
    if(row==3.||row==4.)len=7.;
    float col=mod(st.x+start,len+0.55);
    vec2 xy=vec2(col/120.,(row+1.-fract(st.y))/12.);
    float ink=textureLod(words,xy,clamp(log2(32./size)-.48,0.,4.)).r;
    return ink * (1.-step(len,col));
}
void main(){
    vec2 p=(tex-.5)*vec2(2.5,2.);
    float z=zoom();
    float phase=closeup();
    float lightOn=ease(.68,4.24,playhead);
    vec4 flower=texture(scene,tex);
    float density=resolution.x/1160.;
    float softness=log2(max(.15,density));
    vec3 smallGlow=textureLod(scene,tex,3.7+softness).rgb;
    vec3 blur=textureLod(scene,tex,6.2+softness).rgb;
    float falloff=1.-smoothstep(.85,1.,max(abs(p.x*.8),abs(p.y)));
    vec3 color=vec3(.012,.008,.024);
    color+=vec3(.042,.008,.024)*exp(-dot(p,p)*2.)*lightOn;
    color+=(smallGlow*.113+blur*.122)*lightOn;
    vec2 pixel=p*resolution.y*.5;
    if(flower.a>.03){
        float cell=max(2.8,resolution.x/254.)*z;
        vec2 origin=vec2(420.,672.)*density*z;
        vec2 block=cell*vec2(1.,1.75);
        vec2 center=block*(.5-fract((pixel+origin)/block));
        float label=textureLod(scene,tex+center/resolution,0.).a;
        if(label<.03)label=flower.a;
        float row=clamp(floor((label-.079)*8.7+.5),0.,5.);
        if(label>.896)row=1.;
        float ink=lettering(pixel+origin,row,cell);
        float micro=1.-smoothstep(3.1,6.1,cell);
        vec3 shade=flower.rgb;
        float paper=mix(.50+.108*micro,.169,phase);
        float glyphs=paper+ink*mix(.78,1.18,phase);
        color+=shade*glyphs+shade*shade*.059;
        color+=vec3(.022,.018,.014)*pow(ink,3.);
    }
    // A low reflection breaks up into glints on concentric rings.
    if(p.y<-.52 && phase<.999 && flower.a<.03){
        float depth=-(p.y+.52);
        float ripple=length(vec2(p.x,depth*5.7-.52));
        float chop=sin(depth*294.+p.x*14.-time)*.013+sin(depth*535.-time*1.62+p.x*9.)*.022;
        float waves=pow(.5+.5*cos(28.*ripple-1.85*time+sin(p.x*8.+time)*.34),10.);
        float mask=ease(0.,.13,depth)*(1.-ease(.17,.405,depth))*(1.-ease(.5,1.18,abs(p.x)));
        vec2 mirror=vec2(.5+p.x*.4+chop,.5+(-.55+depth*2.1+chop)*.5);
        vec3 reflectColor=textureLod(scene,mirror,3.+softness).rgb;
        color+=(vec3(.11,.042,.07)+reflectColor*1.26)*(.048+.34*waves)*mask*lightOn*(1.-phase);
    }
    // A quick glint when the last specks close over the bud's point.
    vec2 fromTip=p-vec2(0.,.558);
    float glint=exp(-pow(abs(playhead-4.37)*5.2,2.));
    color+=vec3(1.,.78,.37)*glint*(exp(-length(fromTip)*18.)+
        exp(-abs(fromTip.x)*250.-abs(fromTip.y)*18.)+
        exp(-abs(fromTip.x)*18.-abs(fromTip.y)*260.));
    // Morpho wings hinge independently about the thorax.
    vec2 pos=butterfly(time);
    float angle=.36*sin(2.*time)+.4*cos(.91*time)+.12;
    angle=mix(.47*cos(2.65*playhead-2.),angle,ease(4.,6.,playhead));
    vec2 b=turn(angle)*(p-pos)/(.158+.043*(1.-ease(3.2,6.,playhead))-.012*sin(time*2.));
    float flutter=sin(14.*time+.84*sin(4.*time));
    float span=.754+.226*flutter;
    float side=sign(b.x);
    vec2 q=vec2(abs(b.x)/(span*(1.+side*.13)),b.y);
    q.y-=q.x*(.10-.23*flutter);
    vec4 m=texture(wing,vec2(q.x,(1.-q.y)*.5));
    if(q.x<1.&&abs(q.y)<1.){
        m.rgb*=.915+.135*flutter+.11*side;
        float ink=lettering(pixel+vec2(1280.),7.+step(.44,q.x),max(2.2,resolution.x/297.));
        color=mix(color,m.rgb*(.63+.8*ink),m.a);
    }
    color+=vec3(.044,.206,.062)*exp(-dot(b,b)*1.63);
    color+=(noise(gl_FragCoord.xy)-.5)*.008;
    result=vec4(mix(vec3(.012,.008,.024),color,mix(falloff,1.-smoothstep(.75,1.,max(abs(p.x*.8),abs(p.y))),phase)),1.);
}
// :: dustVertex
out vec4 tint;
out float rays;
void main(){
    float i=float(gl_VertexID);
    float a=hash(i+713.),b=hash(i+3.),c=hash(i+78.),d=hash(i+245.);
    vec2 p;
    vec3 col;
    float alpha;
    float size;
    float t=time;
    rays=0.;
    if(i<380.){
        float tLife=fract(c+t*(.12+d*.07));
        p=vec2(2.36*(a-.5)+.056*sin(t+c*8.),1.76*(b-.5)+.088*(tLife-.5));
        alpha=pow(max(sin(tLife*PI),0.),3.)*(.19+.71*b)*(.68+.32*sin((t*c+3.*a)*4.));
        col=mix(vec3(1.,.22,.39),vec3(1.,.74,.30),c);
        size=1.2+pow(d,4.)*3.1;
        if(i<42.){rays=1.;size+=17.*c;alpha*=1.75;}
        if(i>=42.&&i<76.){
            float f=fract(.22*t+a);
            p=vec2((b-.5)*.74+.035*cos(5.*f+TAU*d),.045+f*.65-.115*c);
            alpha=ease(3.82,5.4,t)*.86*pow(sin(f*PI),2.);
            size=2.+c*5.;
            col=vec3(1.,.67,.22);
        }
    } else if(i<2600.) {
        float life=fract(t*.81+c);
        float past=t-life*1.235;
        p=butterfly(past);
        float w=.018+.145*life;
        p+=vec2(sin(TAU*a),cos(TAU*a))*w*pow(d,.62);
        p+=vec2(.026*sin(6.*a+life*5.)*life,-.126*life*life);
        alpha=(1.-life)*(1.-life)*(.24+.57*d)*ease(-3.24,-2.93,past);
        col=mix(vec3(.101,1.,.386),vec3(.99,.994,.567),b);
        size=1.22+2.42*pow(a,4.);
    }else{
        // Each mote starts exactly where the butterfly was at emission.
        // Dust curls inwards, settles on the bud, and changes from gold to pink.
        float h=b;
        float radius=.012+.304*pow(max(0.,sin(PI*h)),.79)*(1.24-.47*h);
        float birth=.09+3.32*h+.31*(d-.5);
        float age=playhead-birth;
        float k=ease(0.,.61+.22*a,age);
        vec2 source=butterfly(birth-3.);
        vec2 dest=vec2(radius*sin(c*TAU),-.451+1.017*h-.038*sin(PI*h)*cos(c*TAU));
        vec2 tail=vec2(.099*sin(53.*a),.074*cos(31.*c))*d;
        p=mix(source+tail*.19,dest,k);
        p+=sin(k*PI)*(vec2(.081*cos(TAU*c),-.175+.20*a)+tail);
        p+=tail*.15*(1.-ease(.76,1.18,age));
        alpha=ease(0.,.13,age)*(1.-ease(.74,1.24+.20*d,age));
        alpha*=.36+.47*d+.155*cos(22.*age+TAU*b);
        col=mix(vec3(.42,1.,.31),vec3(1.,.79,.21),ease(.01,.30,age));
        col=mix(col,vec3(1.,.28,.52),ease(.55,1.18,age));
        size=1.26+2.25*pow(d,3.);
        if(a>.965){rays=1.;size=9.+21.*c;alpha*=1.75;col=vec3(1.,.91,.55);}
        if(age<0.||age>1.5) p=vec2(3.);
    }
    alpha*=1.-ease(.88,1.,max(abs(p.x*.8),abs(p.y)));
    if(i<380.)alpha*=1.-.8*closeup();
    gl_Position=vec4(p*vec2(.8,1.),0.,1.);
    gl_PointSize=max(1.,size*resolution.x/1000.);
    tint=vec4(col,alpha);
}
// :: dustFragment
in vec4 tint;
in float rays;
out vec4 result;
void main(){
    vec2 p=gl_PointCoord*2.-1.;
    float k=length(p);
    float alpha=max(0.,1.-k);
    if(rays>.5)alpha=pow(alpha,4.)+pow(alpha,1.48)*exp(-abs(p.x*p.y)*99.);
    result=vec4(tint.rgb,alpha*tint.a);
}
