// Draws a texture over GameMaker's render target with OpenGL or OpenGL ES, and puts back all of OpenGL's state that it touched.
// The file that includes it has OpenGL's headers, and gives: kKind, kBound (the kind of texture), modern() (vertex array and
// sampler objects) and shaders(vertex, pixel).
#pragma once
GLuint compile(GLenum kind, const char* src, std::string& err)
{
    const GLuint s = glCreateShader(kind);
    glShaderSource(s, 1, &src, nullptr);
    glCompileShader(s);
    GLint ok = 0;
    glGetShaderiv(s, GL_COMPILE_STATUS, &ok);
    if (!ok) { char log[512] = {}; glGetShaderInfoLog(s, 511, nullptr, log); err = std::string("OpenGL: ") + log; }
    return s;
}
struct Toggle
{
    GLenum what;
    GLboolean was;
    explicit Toggle(GLenum w) : what(w), was(glIsEnabled(w)) { if (was) glDisable(w); }
    ~Toggle() { if (was) glEnable(what); }
};

// What draws the picture over GameMaker's: one for all pictures
struct Blitter
{
    GLuint program = 0, quad = 0, vao = 0;
    GLint sampler = -1, size = -1;
    bool make(std::string& error)
    {
        if (program) return true;
        const char *v = nullptr, *p = nullptr;
        shaders(v, p);
        const GLuint vs = compile(GL_VERTEX_SHADER, v, error), fs = compile(GL_FRAGMENT_SHADER, p, error);
        if (!error.empty()) return false;
        const GLuint m = glCreateProgram();
        glAttachShader(m, vs);
        glAttachShader(m, fs);
        glBindAttribLocation(m, 0, "p");
        glLinkProgram(m);
        glDeleteShader(vs);
        glDeleteShader(fs);
        GLint ok = 0;
        glGetProgramiv(m, GL_LINK_STATUS, &ok);
        if (!ok) { glDeleteProgram(m); error = "OpenGL: the program that shows the picture did not link"; return false; }
        sampler = glGetUniformLocation(m, "t");
        size = glGetUniformLocation(m, "size");
        GLint old = 0;
        glGetIntegerv(GL_ARRAY_BUFFER_BINDING, &old);
        static const float xy[] = {-1, -1, 1, -1, -1, 1, 1, 1};
        glGenBuffers(1, &quad);
        glBindBuffer(GL_ARRAY_BUFFER, quad);
        glBufferData(GL_ARRAY_BUFFER, sizeof xy, xy, GL_STATIC_DRAW);
        glBindBuffer(GL_ARRAY_BUFFER, static_cast<GLuint>(old));
        if (modern()) glGenVertexArrays(1, &vao);
        program = m;
        return true;
    }
    void free()
    {
        if (program) glDeleteProgram(program);
        if (quad) glDeleteBuffers(1, &quad);
        if (vao) glDeleteVertexArrays(1, &vao);
        program = quad = vao = 0;
    }
    // Everything of OpenGL's state that it touches is put back: GameMaker remembers what it has set
    bool draw(GLuint texture, int w, int h)
    {
        while (glGetError() != GL_NO_ERROR) {}   // left there by the game
        const bool m = modern();
        GLint was = 0, unit = 0, tex = 0, vbo = 0, old = 0, smp = 0;
        GLint en = 0, sz = 0, type = 0, norm = 0, stride = 0, abuf = 0;
        GLvoid* ptr = nullptr;
        GLboolean mask[4], depth = 0;
        glGetIntegerv(GL_CURRENT_PROGRAM, &was);
        glGetIntegerv(GL_ACTIVE_TEXTURE, &unit);
        glActiveTexture(GL_TEXTURE0);
        glGetIntegerv(kBound, &tex);
        glGetIntegerv(GL_ARRAY_BUFFER_BINDING, &vbo);
        if (m)
        {
            glGetIntegerv(GL_VERTEX_ARRAY_BINDING, &old);
            glBindVertexArray(vao);
            glGetIntegerv(GL_SAMPLER_BINDING, &smp);
            if (smp) glBindSampler(0, 0);
        }
        else
        {
            glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_ENABLED, &en);
            glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_SIZE, &sz);
            glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_TYPE, &type);
            glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_NORMALIZED, &norm);
            glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_STRIDE, &stride);
            glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_BUFFER_BINDING, &abuf);
            glGetVertexAttribPointerv(0, GL_VERTEX_ATTRIB_ARRAY_POINTER, &ptr);
        }
        glGetBooleanv(GL_COLOR_WRITEMASK, mask);
        glGetBooleanv(GL_DEPTH_WRITEMASK, &depth);
        {
            Toggle a(GL_BLEND), b(GL_DEPTH_TEST), c(GL_CULL_FACE), d(GL_SCISSOR_TEST), e(GL_STENCIL_TEST);
            glColorMask(1, 1, 1, 1);
            glDepthMask(0);
            glUseProgram(program);
            glBindTexture(kKind, texture);
            glUniform1i(sampler, 0);
            if (size >= 0) glUniform2f(size, static_cast<float>(w), static_cast<float>(h));
            glBindBuffer(GL_ARRAY_BUFFER, quad);
            glEnableVertexAttribArray(0);
            glVertexAttribPointer(0, 2, GL_FLOAT, 0, 0, nullptr);
            glDrawArrays(GL_TRIANGLE_STRIP, 0, 4);
        }
        if (m)
        {
            glBindVertexArray(static_cast<GLuint>(old));
            if (smp) glBindSampler(0, static_cast<GLuint>(smp));
        }
        else
        {
            glBindBuffer(GL_ARRAY_BUFFER, static_cast<GLuint>(abuf));
            if (sz) glVertexAttribPointer(0, sz, static_cast<GLenum>(type), static_cast<GLboolean>(norm), stride, ptr);
            if (!en) glDisableVertexAttribArray(0);
        }
        glBindBuffer(GL_ARRAY_BUFFER, static_cast<GLuint>(vbo));
        glColorMask(mask[0], mask[1], mask[2], mask[3]);
        glDepthMask(depth);
        glBindTexture(kKind, static_cast<GLuint>(tex));
        glActiveTexture(static_cast<GLenum>(unit));
        glUseProgram(static_cast<GLuint>(was));
        return glGetError() == GL_NO_ERROR;
    }
};
