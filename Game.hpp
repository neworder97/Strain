#pragma once
#include <algorithm>
#include <cmath>
#include <array>

namespace strain {
struct Hostile {
    float x,z,hp,speed,damage,reach;
    float cooldown=0,flash=0;
    bool taken=false;
};
struct Game {
    float x=0,z=0,hp=100,energy=0,stamina=100,delay=0,shield=0,fx=0;
    int ammo=10,xp=0,points=0,rank=1,target=-1,effect=0,boost=0;
    bool bitten=false,won=false,holstered=false;
    std::array<Hostile,5> enemies{{
        {0,11,40,1.6,9,1.6},{-3,24,55,2.5,8,1.5},{3,28,60,1.8,11,1.7},
        {1,41,65,2.8,10,1.6},{0,55,180,1.5,21,2.4}
    }};
    bool over()const{return won||hp<=0;}
    float distance(const Hostile& e)const{return std::hypot(x-e.x,z-e.z);}
    int nearest(float range,bool corpse=false)const{
        int best=-1;
        for(int i=0;i<5;i++){
            const auto &e=enemies[i];
            float d=distance(e);
            if(!e.taken && (e.hp<=0)==corpse && d<=range){best=i;range=d;}
        }
        return best;
    }
    void tick(float dx,float dz,float dt){
        if(over())return;
        float scale=dt*5/std::max(1.f,std::hypot(dx,dz));
        x=std::clamp(x+dx*scale,-5.f,5.f);
        z=std::clamp(z+dz*scale,0.f,62.f);
        delay-=dt; shield-=dt; fx-=dt;
        stamina=std::min(100.f,stamina+dt*14);
        if(!bitten && z>=5){bitten=true;hp-=15;energy=100;}
        if(!bitten)return;
        energy=std::min(100.f,energy+dt*7);
        for(auto &e:enemies){
            if(e.hp<=0)continue;
            e.flash-=dt;e.cooldown-=dt;
            float d=distance(e);
            if(d>13)continue;
            if(d>e.reach){
                e.x+=(x-e.x)*dt*e.speed/d;
                e.z+=(z-e.z)*dt*e.speed/d;
            }else if(e.cooldown<=0){
                if(shield<=0)hp=std::max(0.f,hp-e.damage);
                e.cooldown=1.45f;
            }
        }
        won=hp>0 && z>=61 && enemies.back().hp<=0 && boost>0;
    }
    // 0 pistol, 1 strike, 2 fire, 3 electric pulse
    void attack(int kind){
        if(over()||!bitten||delay>0)return;
        if(kind==0&&(holstered||ammo==0))kind=1;
        if(kind==3&&!holstered)return;
        int t=nearest(kind==0?14:kind==1?2.8f:kind==2?10:6);
        if(t<0 || (kind==1&&stamina<12) || (kind>=2&&energy<25))return;
        target=t;effect=kind;fx=.18f;delay=.34f;
        if(kind==0)--ammo;
        if(kind==1)stamina-=12;
        if(kind>=2)energy-=25;
        for(int i=0;i<5;i++){
            auto &e=enemies[i];
            if(e.hp<=0 || (i!=t && !(kind==3&&distance(e)<=6)))continue;
            e.hp-= (kind==0?23:kind==1?28:kind==2?45:33)+(boost==1?12:0);
            e.flash=.16f;
            if(kind==3)e.cooldown=1.6f;
        }
    }
    void absorb(){
        if(over())return;
        int i=nearest(3,true);if(i<0)return;
        enemies[i].taken=true; xp+=50; ammo+=3;
        hp=std::min(100.f,hp+18);energy=std::min(100.f,energy+30);
        if(xp%100==0){++rank;if(!boost)points=1;}
    }
    void evolve(int choice){
        if(over()||points==0||boost||choice<1||choice>2)return;
        --points;boost=choice;
        if(choice==2)for(auto &e:enemies)e.damage*=.55f;
    }
    void dodge(){
        if(!over()&&stamina>=30&&shield<=0){shield=.55f;stamina-=30;}
    }
};
}
