import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, apikey, content-type, x-client-info, x-supabase-api-version',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { status: 200, headers: corsHeaders })
  if (req.method !== 'POST') return new Response(JSON.stringify({ error: 'Método no permitido' }), { status: 405, headers: { ...corsHeaders, 'Content-Type': 'application/json' } })

  try {
    const authHeader = req.headers.get('Authorization') || ''
    const token = authHeader.replace(/^Bearer\s+/i, '')
    if (!token) return json({ error: 'Sesión requerida' }, 401)

    const url = Deno.env.get('SUPABASE_URL')
    if (!url) throw new Error('Falta la URL del proyecto en el entorno de Edge Functions.')
    const publishableKey = getSupabaseApiKey('SUPABASE_PUBLISHABLE_KEYS', 'SUPABASE_ANON_KEY')
    const secretKey = getSupabaseApiKey('SUPABASE_SECRET_KEYS', 'SUPABASE_SERVICE_ROLE_KEY')
    const callerClient = createClient(url, publishableKey, { global: { headers: { Authorization: `Bearer ${token}` } }, auth: { persistSession: false } })
    const { data: caller, error: authError } = await callerClient.auth.getUser(token)
    if (authError || !caller.user) return json({ error: 'Sesión inválida o expirada' }, 401)

    const admin = createClient(url, secretKey, { auth: { persistSession: false } })
    const { data: callerProfile, error: profileError } = await admin.from('profiles').select('role,is_active').eq('id', caller.user.id).single()
    if (profileError) {
      console.error('Failed to read caller profile during operator authorization.', {
        code: profileError.code,
        message: profileError.message,
      })
      return json({ error: 'No se pudo verificar tu perfil. Revisa los logs de create-operator.' }, 500)
    }
    if (!callerProfile?.is_active || callerProfile.role !== 'coordinator') {
      return json({ error: 'Solo una coordinadora activa puede crear operadores.' }, 403)
    }

    const body = await req.json()
    const display_name = String(body.display_name || '').trim()
    const email = String(body.email || '').trim().toLowerCase()
    const password = String(body.password || '')
    if (!display_name || display_name.length > 80) return json({ error: 'Nombre requerido (máximo 80 caracteres).' }, 400)
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return json({ error: 'Correo electrónico inválido.' }, 400)
    if (password.length < 8) return json({ error: 'La contraseña debe tener al menos 8 caracteres.' }, 400)

    const { data: created, error: createError } = await admin.auth.admin.createUser({ email, password, email_confirm: true, user_metadata: { display_name, requested_role: 'operator' } })
    if (createError) return json({ error: createError.message }, 400)
    // El trigger handle_new_user crea siempre el perfil como operator. Se refuerza el rol aquí.
    const { error: updateError } = await admin.from('profiles').update({ display_name, role: 'operator', is_active: true }).eq('id', created.user.id)
    if (updateError) {
      await admin.auth.admin.deleteUser(created.user.id)
      return json({ error: 'Se creó Auth, pero no fue posible completar el perfil. La cuenta fue revertida.' }, 500)
    }
    return json({ success: true, user_id: created.user.id, email }, 201)
  } catch (e) {
    return json({ error: e?.message || 'Error interno' }, 500)
  }
})

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
}

function getSupabaseApiKey(keySetName: string, legacyName: string): string {
  const keySetValue = Deno.env.get(keySetName)
  if (keySetValue) {
    const keySet: unknown = JSON.parse(keySetValue)
    if (typeof keySet !== 'object' || keySet === null || !('default' in keySet)) {
      throw new Error(`El entorno ${keySetName} debe incluir una clave default.`)
    }
    const defaultKey = keySet.default
    if (typeof defaultKey !== 'string' || !defaultKey.trim()) {
      throw new Error(`El entorno ${keySetName} debe incluir una clave default válida.`)
    }
    return defaultKey
  }

  const legacyKey = Deno.env.get(legacyName)
  if (legacyKey) return legacyKey
  throw new Error(`Falta la clave de API administrada por Supabase: ${keySetName}.`)
}
