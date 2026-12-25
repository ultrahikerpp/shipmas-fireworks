create or replace function public.reject_harmful_shipmas_wish()
returns trigger
language plpgsql
set search_path = pg_catalog
as $function$
begin
  if new.wish ~* '去死(吧)?|死全家|殺(了|死|掉)?(你|妳|他|她|他們|她們)|殺死(你|妳|他|她)|攻擊(你|妳|他|她)|傷害(你|妳|他|她)|希望.{0,6}(去死|死(掉|了)?|受傷|被殺|被打)|祝.{0,6}(去死|死(掉|了)?|受傷|被殺|被打)|(你|妳|他|她)(是|就是|真是|這個|這種|該死)?(白痴|笨蛋|垃圾|廢物|畜生|賤人|王八蛋|混蛋|智障)|.{1,6}(是|就是|真是)(白痴|笨蛋|垃圾|廢物|畜生|賤人|王八蛋|混蛋|智障)|(白痴|笨蛋|垃圾|廢物|畜生|賤人|王八蛋|混蛋|智障)(你|妳|他|她)|kill yourself|i hope you die|you should die|go die|i will kill you|you are an? (idiot|moron|trash|loser|scum|bastard|bitch)|i hope you (die|get hurt)|死ね|死んでしまえ|殺してやる|殺す|くたばれ|消えろ|お前(は)?(バカ|馬鹿|クズ|ゴミ)|죽어라?|죽여버려?|너는 (바보|쓰레기|병신|개새끼)|꺼져' then
    raise exception using
      errcode = 'P0001',
      message = 'WISH_MODERATION_REJECTED';
  end if;

  return new;
end;
$function$;

drop trigger if exists shipmas_wishes_moderation on public.shipmas_wishes;
create trigger shipmas_wishes_moderation
before insert or update of wish on public.shipmas_wishes
for each row
execute function public.reject_harmful_shipmas_wish();
