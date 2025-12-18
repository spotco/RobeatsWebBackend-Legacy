tar_player = Player.where(:rbxname => "HazyLox").first;
ReportEvent.where(:evtid => 1001).where(:param2 => tar_player.rbxid).each { |itr|
  param1_to_str = {
    475652135=>"star1",
    1035847804=>"star1_sale",
    475653584=>"star2",
    1035849460=>"star2_sale",
    475653924=>"star3",
    1035852196=>"star3_sale",
    475654231=>"star4",
    1035853890=>"star4_sale",
    475654890=>"coin1",
    1035863395=>"coin1_sale",
    475655242=>"coin2",
    1035864864=>"coin2_sale",
    475655762=>"coin3",
    1035868479=>"coin3_sale",
    475656086=>"coin4",
    1035870210=>"coin4_sale",
    475657437=>"starterpack",
    1035879997=>"starterpack_sale",
    475657991=>"coinpack",
    1035881611=>"coinpack_sale",
    475658238=>"starpack",
    1035883621=>"starpack_sale",
    1086217067=>"vip1",
    489193981=>"vip2",
    489194500=>"vip3",
    1033869763=>"vip1_sale",
    1033871601=>"vip2_sale",
    1033872570=>"vip3_sale",
    637457214=>"boost5",
    637456790=>"protect5",
    891580459=>"challengepasscomplete",
    891577868=>"challengepassseasonunlock",
    489193523=>"vip1_500"
  };
  print(param1_to_str[itr.param1].nil? ? itr.param1 : param1_to_str[itr.param1]," on ",itr.created_at,"\n");
}