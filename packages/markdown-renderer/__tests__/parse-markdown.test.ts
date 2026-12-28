import { describe, expect, it } from 'vitest'
import { createMarkdownRenderer, sanitizeMarkdownHtml, type MarkdownRendererProps } from '../src/markdown-renderer.js'

const read = (content: string, options: Omit<MarkdownRendererProps, 'content'> = {}) =>
  createMarkdownRenderer({ content, ...options }).html

/** One paragraph, without its tags. */
const line = (content: string, options?: Omit<MarkdownRendererProps, 'content'>) =>
  read(content, options).replace(/^<p>|<\/p>$/g, '')

describe('paragraphs', () => {
  it('joins lines that follow each other, up to an empty one', () => {
    expect(read('one\ntwo\n\nthree')).toBe('<p>one\ntwo</p>\n<p>three</p>')
  })

  it('starts a new line where two spaces or a backslash end one', () => {
    expect(line('one  \ntwo\\\nthree')).toBe('one<br />\ntwo<br />\nthree')
  })

  it('starts one for each line of the text when asked', () => {
    expect(line('one\ntwo', { lineBreaks: true })).toBe('one<br />\ntwo')
  })

  it('reads a text that is indented as a whole as if it were not', () => {
    expect(read('\n    # Title\n\n    Text\n  ')).toBe('<h1>Title</h1>\n<p>Text</p>')
  })

  it('reads the ends of lines of every system', () => {
    expect(read('# A\r\ntext\r\n\r\nmore\rtext')).toBe('<h1>A</h1>\n<p>text</p>\n<p>more\ntext</p>')
  })
})

describe('headings', () => {
  it('may be underlined', () => {
    expect(read('Title\n===\n\nPart\nof it\n---\ntext')).toBe('<h1>Title</h1>\n<h2>Part\nof it</h2>\n<p>text</p>')
  })

  it('may be closed with the marks they begin with', () => {
    expect(read('## Title ##')).toBe('<h2>Title</h2>')
    expect(read('## C#')).toBe('<h2>C#</h2>')
    expect(read('# #tag')).toBe('<h1>#tag</h1>')
  })
})

describe('bold, italic and struck text', () => {
  it.each([
    ['**a *b* c**', '<strong>a <em>b</em> c</strong>'],
    ['***a***', '<em><strong>a</strong></em>'],
    ['***a** b*', '<em><strong>a</strong> b</em>'],
    ['*a**b**c*', '<em>a<strong>b</strong>c</em>'],
    ['~~a~~ ~b~', '<del>a</del> <del>b</del>'],
    ['~~~a~~~', '~~~a~~~'],
    ['a snake_case_name', 'a snake_case_name'],
    ['2 * 3 * 4', '2 * 3 * 4'],
    ['**not closed', '**not closed'],
    ['*a', '*a'],
    ['*a _b* c_', '<em>a _b</em> c_'],
    ['\\*a\\*', '*a*'],
    ['**`a*b`**', '<strong><code>a*b</code></strong>'],
  ])('reads %s', (content, html) => {
    // Three tildes at the start of a line open a block of code.
    expect(line(`x ${content}`)).toBe(`x ${html}`)
  })
})

describe('code in a sentence', () => {
  it.each([
    ['`` a ` b ``', '<code>a ` b</code>'],
    ['`<b> & "c"`', '<code>&lt;b&gt; &amp; &quot;c&quot;</code>'],
    ['`[a](b)`', '<code>[a](b)</code>'],
    ['`not closed', '`not closed'],
  ])('reads %s', (content, html) => expect(line(content)).toBe(html))
})

describe('links', () => {
  it.each([
    ['[a **b**](/c "D")', '<a href="/c" title="D">a <strong>b</strong></a>'],
    ['[a](https://x.com/b_(c))', '<a href="https://x.com/b_(c)">a</a>'],
    ['[a](/b?c=1&d=2)', '<a href="/b?c=1&amp;d=2">a</a>'],
    ['[a]()', '[a]()'],
    ['[a] (b)', '[a] (b)'],
    ['<https://x.com>', '<a href="https://x.com">https://x.com</a>'],
    ['<ada@example.com>', '<a href="mailto:ada@example.com">ada@example.com</a>'],
    ['See https://x.com/a_b_c.', 'See <a href="https://x.com/a_b_c">https://x.com/a_b_c</a>.'],
    ['(https://x.com/a)', '(<a href="https://x.com/a">https://x.com/a</a>)'],
    ['**www.x.com**', '<strong><a href="http://www.x.com">www.x.com</a></strong>'],
    ['[https://x.com](/y)', '<a href="/y">https://x.com</a>'],
    ['[a [b](/c) d](/e)', '[a <a href="/c">b</a> d](/e)'],
  ])('reads %s', (content, html) => expect(line(content)).toBe(html))

  it('finds the address of a name, wherever it stands', () => {
    expect(read('[a][Guide], [guide] and [b].\n\n[guide]: /guide "The guide"')).toBe(
      '<p><a href="/guide" title="The guide">a</a>, <a href="/guide" title="The guide">guide</a> and [b].</p>',
    )
  })

  it('gives the resolver the address as it was written, and escapes what it returns', () => {
    const seen: string[] = []
    const html = line('[a](/b?c&d)', {
      linkResolver: (url) => {
        seen.push(url)
        return `${url}"><b>`
      },
    })
    expect(seen).toEqual(['/b?c&d'])
    expect(html).toBe('<a href="/b?c&amp;d&quot;&gt;&lt;b&gt;">a</a>')
  })

  it.each(['javascript:a()', 'JavaScript:a()', '<java\tscript:a()>', '<\u0001javascript:a()>', 'vbscript:a()'])(
    'never leads to %s',
    (url) => expect(line(`[a](${url})`)).toBe('a'),
  )

  it('cannot leave its address, however the text is cleaned', () => {
    const html = sanitizeMarkdownHtml(line('[a](<x onclick=b>) [c](/onfocus=d)'))
    expect(html).toBe('<a href="x onclick&#61;b">a</a> <a href="/onfocus&#61;d">c</a>')
  })
})

describe('pictures', () => {
  const picture = (src: string, alt: string) =>
    `<img src="${src}" alt="${alt}" loading="lazy" referrerpolicy="no-referrer" />`

  it('shows them with their description, and tells nobody where', () => {
    expect(line('![A *red* boat](/boat.png)')).toBe(picture('/boat.png', 'A red boat'))
    expect(line('[![A boat](/boat.png)](/harbour)')).toBe(`<a href="/harbour">${picture('/boat.png', 'A boat')}</a>`)
  })

  it('links to them instead when asked', () => {
    expect(line('![A boat](/boat.png)', { images: false })).toBe('<a href="/boat.png">A boat</a>')
  })

  it('shows only those that the app allows, and links to the others', () => {
    const allowImage = (url: string) => new URL(url, 'https://a.com').hostname === 'a.com'
    expect(line('![A boat](/boat.png)', { allowImage })).toContain('<img src="/boat.png"')
    expect(line('![A boat](//b.com/boat.png)', { allowImage })).toBe('<a href="//b.com/boat.png">A boat</a>')
    expect(line('![A boat][x]\n\n[x]: https://b.com/?q=1', { allowImage })).not.toContain('<img')
    expect(line('![A boat](/boat.png)', { allowImage, images: false })).not.toContain('<img')
  })

  it('shows none that is a script', () => {
    expect(line('![a](javascript:b)')).toBe('a')
  })
})

describe('lists', () => {
  it('stand in one another', () => {
    expect(read('- a\n  - b\n    1. c\n- d')).toBe(
      '<ul>\n<li>a\n<ul>\n<li>b\n<ol>\n<li>c</li>\n</ol></li>\n</ul></li>\n<li>d</li>\n</ul>',
    )
  })

  it('have gaps when the text has', () => {
    expect(read('- a\n\n- b')).toBe('<ul>\n<li><p>a</p></li>\n<li><p>b</p></li>\n</ul>')
    expect(read('- a\n\n  more\n- b')).toBe('<ul>\n<li><p>a</p>\n<p>more</p></li>\n<li><p>b</p></li>\n</ul>')
    expect(read('- a\n  - b\n\n  - c\n- d')).toContain('<li>d</li>')
  })

  it('begin with the number that is written', () => {
    expect(read('3. a\n4. b')).toBe('<ol start="3">\n<li>a</li>\n<li>b</li>\n</ol>')
    expect(read('1) a')).toBe('<ol>\n<li>a</li>\n</ol>')
  })

  it('go on with a line that is not indented, and end with a paragraph after a gap', () => {
    expect(read('- a\nmore\n\ntext')).toBe('<ul>\n<li>a\nmore</li>\n</ul>\n<p>text</p>')
  })

  it('hold code', () => {
    expect(read('- a\n  ```\n  b\n\n    c\n  ```\n- d')).toBe(
      '<ul>\n<li>a\n<pre><code>b\n\n  c</code></pre></li>\n<li>d</li>\n</ul>',
    )
  })

  it('show what is done', () => {
    expect(read('- [x] a\n- [ ] b\n- [c] d')).toBe(
      '<ul>\n' +
        '<li class="task-list-item"><label><input type="checkbox" disabled checked /> a</label></li>\n' +
        '<li class="task-list-item"><label><input type="checkbox" disabled /> b</label></li>\n' +
        '<li>[c] d</li>\n</ul>',
    )
  })

  it('do not begin in a paragraph with a year', () => {
    expect(read('It opened in\n1986. It closed.')).toBe('<p>It opened in\n1986. It closed.</p>')
  })
})

describe('quotes', () => {
  it('hold every other block', () => {
    expect(read('> # A\n> - b\n>\n> > c')).toBe(
      '<blockquote>\n<h1>A</h1>\n<ul>\n<li>b</li>\n</ul>\n<blockquote>\n<p>c</p>\n</blockquote>\n</blockquote>',
    )
  })

  it('join their lines, and go on without the sign', () => {
    expect(read('> a\n> b\nc\n\nd')).toBe('<blockquote>\n<p>a\nb\nc</p>\n</blockquote>\n<p>d</p>')
  })
})

describe('blocks of code', () => {
  it('end with at least the marks they begin with', () => {
    expect(read('````md\n```js\na\n```\n````')).toBe(
      '<pre><code class="language-md">```js\na\n```</code></pre>',
    )
    expect(read('~~~\na\n~~~\nb')).toBe('<pre><code>a</code></pre>\n<p>b</p>')
  })

  it('take the first word as the language', () => {
    expect(read('```ts title="a"\nb\n```')).toBe('<pre><code class="language-ts">b</code></pre>')
  })

  it('may be indented instead', () => {
    expect(read('a\n\n    b\n\n      c\n\nd')).toBe('<p>a</p>\n<pre><code>b\n\n  c</code></pre>\n<p>d</p>')
  })

  it('mark up what they know when asked', () => {
    expect(read('```js\nreturn 1\n```', { highlight: true })).toBe(
      '<pre><code class="language-js"><span class="token keyword">return</span> <span class="token number">1</span></code></pre>',
    )
    expect(read('```nothing\nreturn 1\n```', { highlight: true })).toBe(
      '<pre><code class="language-nothing">return 1</code></pre>',
    )
  })

  it('keep what looks like the attribute of a script', () => {
    const html = sanitizeMarkdownHtml(read('```\n<b onClick={go}>\n```\n\n`<b onClick={go}>`'))
    expect(html).toBe(
      '<pre><code>&lt;b onClick&#61;{go}&gt;</code></pre>\n<p><code>&lt;b onClick&#61;{go}&gt;</code></p>',
    )
  })
})

describe('tables', () => {
  it('have a head, rows and columns that stand to a side', () => {
    expect(read('| A | B |\n| :-: | --: |\n| 1 | `a \\| b` |\n| 2 |\n\ntext')).toBe(
      '<table>\n<thead>\n<tr><th align="center">A</th><th align="right">B</th></tr>\n</thead>\n<tbody>\n' +
        '<tr><td align="center">1</td><td align="right"><code>a | b</code></td></tr>\n' +
        '<tr><td align="center">2</td><td align="right"></td></tr>\n</tbody>\n</table>\n<p>text</p>',
    )
  })

  it('need as many columns under the head as in it', () => {
    expect(read('a | b\n--- | --- | ---')).not.toContain('<table>')
  })
})

describe('a text that nobody can trust', () => {
  it.each([
    ['brackets', '['.repeat(50_000) + ']'.repeat(50_000)],
    ['links', '[a]('.repeat(50_000)],
    ['spaces in a link', `[a](${' '.repeat(100_000)}`],
    ['pictures', '!['.repeat(50_000) + '](a)'.repeat(50_000)],
    ['stars', '*a '.repeat(50_000) + 'b* '.repeat(50_000)],
    ['underscores', 'a_ '.repeat(50_000) + '_a '.repeat(50_000)],
    ['backticks', '`'.repeat(100_000) + ' ``'],
    ['quotes', '>'.repeat(100_000)],
    ['lists', '- + '.repeat(25_000)],
    ['addresses', 'https://a.b/*'.repeat(20_000)],
    ['bars', '|'.repeat(100_000) + '\n' + '-|'.repeat(50_000)],
  ])('takes no more time than its length asks for: %s', (_, content) => {
    // The time this process worked, not the time that passed, as other work may share the machine.
    const start = process.cpuUsage()
    read(content)
    const { user, system } = process.cpuUsage(start)
    expect((user + system) / 1000).toBeLessThan(2_000)
  })
})
