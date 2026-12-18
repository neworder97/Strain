#include "Game.hpp"
#include <cassert>
using strain::Game;
int main(){
    Game g;
    g.tick(0,1,1);assert(g.bitten&&g.hp==85);
    g.attack(0);g.attack(0);assert(g.ammo==9);
    g.holstered=true;g.tick(0,0,.4);g.attack(3);
    assert(g.energy==75 && g.enemies[0].hp<=0);
    g.absorb();assert(!g.xp);
    g.z=10;g.absorb();g.absorb();assert(g.xp==50);
    g.dodge();assert(g.shield>0);
    Game dead;for(int i=0;i<2000;i++)dead.tick(0,i<100,1.f/60);
    assert(dead.over()&&!dead.won);
    for(int choice:{1,2}){
        Game run;
        for(int i=0;i<3600&&!run.over();i++){
            int corpse=run.nearest(20,true);
            float dx=0,dz=1;
            if(corpse>=0){dx=run.enemies[corpse].x-run.x;dz=run.enemies[corpse].z-run.z;}
            run.tick(dx,dz,1.f/60);
            run.attack(2);run.attack(0);run.absorb();run.evolve(choice);
        }
        assert(run.won&&run.rank>=2&&run.boost==choice);
    }
}
