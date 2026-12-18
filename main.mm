#import <UIKit/UIKit.h>
#import <SceneKit/SceneKit.h>
#include "Game.hpp"
using namespace strain;
static UIColor *rgb(int n){
    return [UIColor colorWithRed:((n>>16)&255)/255. green:((n>>8)&255)/255. blue:(n&255)/255. alpha:1];
}
static SCNNode *block(SCNNode *parent,float x,float y,float z,float w,float h,float d,int tint,bool lit=false){
    SCNBox *shape=[SCNBox boxWithWidth:w height:h length:d chamferRadius:MIN(.06,MIN(w,h)*.12)];
    shape.firstMaterial.diffuse.contents=rgb(tint);
    if(lit)shape.firstMaterial.emission.contents=rgb(tint);
    SCNNode *n=[SCNNode nodeWithGeometry:shape];
    n.position=SCNVector3Make(x,y,z);
    [parent addChildNode:n];return n;
}
static SCNNode *figure(SCNNode *root,bool hero,float size){
    SCNNode *n=[SCNNode node];[root addChildNode:n];
    n.scale=SCNVector3Make(size,size,size);
    for(int s:{-1,1}){
        block(n,s*.17,.38,0,.24,.76,.31,0x29313a);
        block(n,s*.43,1.12,hero?-.1:.32,.19,.23,hero?.48:.84,hero?0x557477:0x985052);
    }
    block(n,0,1.07,0,.68,.79,.45,hero?0x426068:0x6e333c);
    block(n,0,1.68,0,.42,.48,.44,hero?0x202832:0xad8777);
    block(n,0,1.3,hero?.24:.234,.42,.065,.04,hero?0x62e1d0:0xff412e,true);
    if(hero)block(n,0,.97,.26,.47,.47,.18,0x222b31);
    else block(n,0,1.7,.23,.32,.05,.04,0xff381c,true);
    return n;
}
@interface Street : UIViewController
@end
@implementation Street {
    Game g;
    SCNNode *hero,*camera,*mob[5],*beam,*barrier;
    UILabel *stats,*goal;
    UIButton *keys[10];
    UIView *pad,*thumb;
    float mx,mz;
    double last;
}
-(BOOL)prefersStatusBarHidden{return YES;}
-(UILabel*)label:(int)size{
    UILabel *l=[UILabel new];l.textColor=rgb(0xf2eee1);
    l.font=[UIFont monospacedSystemFontOfSize:size weight:UIFontWeightBold];
    l.textAlignment=NSTextAlignmentCenter;l.adjustsFontSizeToFitWidth=YES;
    l.backgroundColor=[UIColor colorWithWhite:0 alpha:.55];
    [self.view addSubview:l];return l;
}
-(void)viewDidLoad{
    [super viewDidLoad];
    SCNView *v=[[SCNView alloc]initWithFrame:self.view.bounds];
    v.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:v];v.scene=[SCNScene scene];
    SCNNode *world=v.scene.rootNode;
    v.scene.background.contents=rgb(0x15242e);
    v.scene.fogColor=rgb(0x243a43);v.scene.fogStartDistance=12;v.scene.fogEndDistance=39;
    camera=[SCNNode node];camera.camera=[SCNCamera camera];camera.camera.fieldOfView=62;
    [world addChildNode:camera];v.pointOfView=camera;
    SCNNode *light=[SCNNode node];light.light=[SCNLight light];light.light.type=SCNLightTypeAmbient;
    light.light.color=rgb(0x96b3c8);[world addChildNode:light];
    SCNNode *lamp=[SCNNode node];lamp.light=[SCNLight light];lamp.light.type=SCNLightTypeOmni;
    lamp.position=SCNVector3Make(1,0,-6);lamp.light.attenuationEndDistance=19;
    [camera addChildNode:lamp];
    block(world,0,-.14,-30,18,.25,95,0x30383e);
    for(int i=-1;i<12;i++){
        float z=-6*i;
        block(world,0,.01,z,.12,.02,2,0xae9664);
        for(int s:{-1,1}){
            block(world,s*6.8,.12,z,2,.25,6,0x59646b);
            block(world,s*10,4,z,5,8+(i+2)%4,5.85,0x354351);
            for(int j=0;j<3;j++)for(int k=-1;k<2;k++){
                bool warm=(i*7+j*2+k+s)%9==0;
                block(world,s*7.48,1.7+j*2.55,z+k*1.65,.08,1.3,.94,warm?0xe29255:0x111c29,warm);
            }
            if((i+s+2)%3==0){
                block(world,s*6,1.9,z,.11,3.8,.11,0x191e24);
                block(world,s*6,3.8,z,.45,.16,.48,0xff733e,true);
                block(world,s*6.5,.48,z+1.4,1,.9,1.1,0x705849);
            }
        }
    }
    block(world,0,4,-64,14,.6,1,0x465862);
    for(int s:{-1,1})block(world,s*5.7,2,-64,.5,4,.5,0x627677);
    barrier=block(world,0,1,-64,11,.22,.2,0xff4433,true);
    hero=figure(world,true,1);
    for(int i=0;i<5;i++)mob[i]=figure(world,false,i==4?1.65:1);
    beam=block(world,0,0,0,.065,.065,1,0xffffff,true);
    stats=[self label:14];goal=[self label:15];goal.textColor=rgb(0x8bf4de);
    pad=[UIView new];pad.backgroundColor=[UIColor colorWithWhite:1 alpha:.13];pad.layer.cornerRadius=61;
    [self.view addSubview:pad];thumb=[[UIView alloc]initWithFrame:CGRectMake(0,0,46,46)];
    thumb.backgroundColor=rgb(0x83cfc3);thumb.layer.cornerRadius=23;thumb.userInteractionEnabled=NO;
    [pad addSubview:thumb];thumb.center=CGPointMake(61,61);
    [pad addGestureRecognizer:[[UIPanGestureRecognizer alloc]initWithTarget:self action:@selector(move:)]];
    NSArray *names=@[@"SHOOT",@"STRIKE",@"FIRE",@"ARC",@"ABSORB",@"DODGE",@"HOLSTER",@"POWER",@"ARMOR",@"RETRY"];
    for(int i=0;i<10;i++){
        UIButton *b=[UIButton buttonWithType:UIButtonTypeSystem];keys[i]=b;b.tag=i;
        [b setTitle:names[i] forState:UIControlStateNormal];b.tintColor=UIColor.whiteColor;
        b.titleLabel.font=[UIFont boldSystemFontOfSize:12];b.layer.cornerRadius=13;
        b.backgroundColor=[rgb(i==2?0xa54225:i==3?0x215787:i>=7?0x17655d:0x233440) colorWithAlphaComponent:.92];
        [b addTarget:self action:@selector(tap:) forControlEvents:UIControlEventTouchDown];[self.view addSubview:b];
    }
    CADisplayLink *link=[CADisplayLink displayLinkWithTarget:self selector:@selector(frame:)];
    link.preferredFramesPerSecond=60;[link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
}
-(void)viewDidLayoutSubviews{
    [super viewDidLayoutSubviews];CGRect r=self.view.safeAreaLayoutGuide.layoutFrame;
    CGFloat x=CGRectGetMinX(r),y=CGRectGetMinY(r),w=r.size.width,h=r.size.height;
    stats.frame=CGRectMake(x,y,w,24);goal.frame=CGRectMake(x,y+25,w,28);
    pad.frame=CGRectMake(x+14,y+h-137,122,122);
    for(int i=0;i<7;i++)keys[i].frame=CGRectMake(x+w-78*(3-i%3),y+h-56-53*(i/3),73,47);
    for(int i=7;i<9;i++)keys[i].frame=CGRectMake(x+w/2+(i-8)*105+2,y+60,101,45);
    keys[9].frame=CGRectMake(x+w/2-70,y+h/2-24,140,48);
}
-(void)move:(UIPanGestureRecognizer*)p{
    CGPoint q=[p locationInView:pad];mx=(q.x-61)/42;mz=(61-q.y)/42;
    float d=std::max(1.f,std::hypot(mx,mz));mx/=d;mz/=d;
    if(p.state!=UIGestureRecognizerStateChanged&&p.state!=UIGestureRecognizerStateBegan)mx=mz=0;
    thumb.center=CGPointMake(61+42*mx,61-42*mz);
}
-(void)tap:(UIButton*)b{
    int i=(int)b.tag;
    if(i<4)g.attack(i);
    if(i==4)g.absorb();
    if(i==5)g.dodge();
    if(i==6)g.holstered=!g.holstered;
    if(i==7||i==8)g.evolve(i-6);
    if(i==9){g=Game{};mx=mz=0;}
}
-(void)frame:(CADisplayLink*)l{
    g.tick(mx,mz,std::min(.05,l.timestamp-last));last=l.timestamp;
    hero.position=SCNVector3Make(g.x,0,-g.z);
    hero.opacity=g.shield>0?.45:1;
    camera.position=SCNVector3Make(g.x*.75,5,6-g.z);
    [camera lookAt:SCNVector3Make(g.x,.9,-g.z-3)];
    for(int i=0;i<5;i++){
        auto &e=g.enemies[i];SCNNode *m=mob[i];m.hidden=e.taken;
        m.position=SCNVector3Make(e.x,e.hp<=0?.19:0,-e.z);
        m.eulerAngles=SCNVector3Make(e.hp<=0?1.57:0,atan2f(g.x-e.x,e.z-g.z),0);
        m.opacity=e.flash>0&&e.hp>0?.4:1;
    }
    beam.hidden=g.fx<=0||g.target<0;
    if(!beam.hidden){
        auto &e=g.enemies[g.target];beam.position=SCNVector3Make((g.x+e.x)/2,1.2,-(g.z+e.z)/2);
        beam.scale=SCNVector3Make(1,1,g.distance(e));
        beam.eulerAngles=SCNVector3Make(0,atan2f(e.x-g.x,g.z-e.z),0);
        beam.geometry.firstMaterial.emission.contents=rgb(g.effect==3?0x27bfff:g.effect==2?0xff4210:0xffdf8b);
    }
    barrier.hidden=g.boost&&g.enemies.back().hp<=0;
    stats.text=[NSString stringWithFormat:@"EZEKIEL   HP %d   ENERGY %d   STAMINA %d   AMMO %d   LV %d   XP %d",(int)g.hp,(int)g.energy,(int)g.stamina,g.ammo,g.rank,g.xp];
    goal.text=g.won?@"GATE 07   /   Bite concealed. You made it.":g.hp<=0?@"MORVANE   /   Signal lost":!g.bitten?@"THE BITE   /   Drag the left stick forward to reach Gate 07":g.points?@"Choose a mutation — stronger attacks or damage resistance":g.nearest(3,true)>=0?@"Tap ABSORB to recover and gain 50 XP":!g.boost?@"Bitten. Still human. Kill and absorb two infected to evolve.":g.enemies.back().hp>0?@"Kill the Warden ahead. Holster to unlock ARC.":@"Move forward to Gate 07";
    for(int i=0;i<7;i++)keys[i].hidden=g.over()||!g.bitten;
    keys[3].enabled=g.holstered;keys[4].enabled=g.nearest(3,true)>=0;
    [keys[6] setTitle:g.holstered?@"DRAW":@"HOLSTER" forState:UIControlStateNormal];
    [keys[0] setTitle:g.holstered||!g.ammo?@"STRIKE":@"SHOOT" forState:UIControlStateNormal];
    keys[7].hidden=keys[8].hidden=!g.points||g.over();keys[9].hidden=!g.over();
    [keys[9] setTitle:g.won?@"PLAY AGAIN":@"RETRY" forState:UIControlStateNormal];
}
@end
@interface App : UIResponder <UIApplicationDelegate>
@property(strong,nonatomic) UIWindow *window;
@end
@implementation App
-(BOOL)application:(UIApplication*)app didFinishLaunchingWithOptions:(NSDictionary*)options{
    self.window=[[UIWindow alloc]initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController=[Street new];[self.window makeKeyAndVisible];return YES;
}
@end
int main(int argc,char **argv){@autoreleasepool{return UIApplicationMain(argc,argv,nil,NSStringFromClass(App.class));}}
