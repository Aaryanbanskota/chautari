import { createClient } from 'npm:@supabase/supabase-js@2';
import { AccessToken } from 'npm:livekit-server-sdk@2.14.0';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const authorization = request.headers.get('Authorization');
    if (!authorization?.startsWith('Bearer ')) {
      return json({ error: 'Authentication required.' }, 401);
    }

    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY');
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
    const livekitUrl = Deno.env.get('LIVEKIT_URL');
    const livekitApiKey = Deno.env.get('LIVEKIT_API_KEY');
    const livekitApiSecret = Deno.env.get('LIVEKIT_API_SECRET');
    if (!supabaseUrl || !anonKey || !serviceRoleKey || !livekitUrl || !livekitApiKey || !livekitApiSecret) {
      return json({ error: 'Call service is not configured.' }, 503);
    }

    const accessToken = authorization.slice('Bearer '.length);
    const authClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: `Bearer ${accessToken}` } },
    });
    const { data: { user }, error: userError } = await authClient.auth.getUser();
    if (userError || !user) return json({ error: 'Authentication required.' }, 401);

    const body = await request.json();
    const communityId = body?.community_id;
    if (typeof communityId !== 'string' || !/^[0-9a-f-]{36}$/i.test(communityId)) {
      return json({ error: 'Invalid community.' }, 400);
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey);
    const { data: membership, error: membershipError } = await adminClient
      .from('memberships')
      .select('status, role, communities!inner(id, name, logo_url, lifecycle_state)')
      .eq('user_id', user.id)
      .eq('community_id', communityId)
      .maybeSingle();
    if (membershipError) return json({ error: 'Could not verify membership.' }, 500);
    if (!membership || membership.status !== 'APPROVED') {
      return json({ error: 'Only approved members can join this call.' }, 403);
    }
    const community = membership.communities as { id: string; name: string; logo_url: string | null; lifecycle_state: string };
    if (community.lifecycle_state !== 'ACTIVE') return json({ error: 'This community is unavailable.' }, 403);

    const roomName = `community_${community.id}_audio`;
    const token = new AccessToken(livekitApiKey, livekitApiSecret, {
      identity: user.id,
      name: user.user_metadata?.display_name ?? user.email ?? user.id,
      ttl: '10m',
    });
    token.addGrant({
      room: roomName,
      roomJoin: true,
      canPublish: true,
      canSubscribe: true,
      canPublishData: false,
    });

    return json({
      token: await token.toJwt(),
      server_url: livekitUrl,
      room_name: roomName,
      community_name: community.name,
      community_logo_url: community.logo_url,
    });
  } catch (error) {
    console.error('livekit-token failed', error);
    return json({ error: 'Unable to join the community call.' }, 500);
  }
});

function json(body: Record<string, unknown>, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}
