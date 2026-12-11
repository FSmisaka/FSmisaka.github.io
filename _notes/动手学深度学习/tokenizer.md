---
title: "Tokenizer"
date: 2026-10-13
parent_note_url: "/notes/动手学深度学习/"
parent_note_title: "《动手学深度学习》"
---

## 常用的 Tokenizer

Compression Ratio：$\frac{bytes}{token}$，平均每个 token 可以表征多少个 Bytes  
vocab_size 越大，Compression Ratio 越大，encode 之后的序列越短

同样的单词，出现在句子开始、和出现在句子中间，表征往往不一样

### 过时的

- **character** tokenizer  
    ord()。词表很大，根据 [Wikipedia](https://en.wikipedia.org/wiki/List_of_Unicode_characters)，大概是 150k 左右  
    缺点：词表太大、词表中的某些 character 太稀有
- **byte** tokenizer  
    每个 btye 转换成一个 Unicode (UTF-8)  
    缺点：vocab_size 只有 256，Compression Ratio = 1 太低，encode 之后的序列太长
- **word** tokenizer  
    用分词方法来分词  
    优点：Token 是有语义的  
    缺点：词表不固定，词表太大

```python
class CharacterTokenizer:
    """Represent a string as a sequence of Unicode code points."""
    def encode(self, string: str) -> list[int]:
        return list(map(ord, string))
    def decode(self, indices: list[int]) -> str:
        return "".join(map(chr, indices))

class ByteTokenizer:
    """Represent a string as a sequence of bytes."""
    def encode(self, string: str) -> list[int]:
        string_bytes = string.encode("utf-8")  
        indices = list(map(int, string_bytes))  
        return indices
    def decode(self, indices: list[int]) -> str:
        string_bytes = bytes(indices)  
        string = string_bytes.decode("utf-8")  
        return string

sentence = "你好! I Love you~ 🌍"
print(
    "Character Tknz: \n", 
    CharacterTokenizer().encode(sentence), 
    "\nlen: ", 
    len(CharacterTokenizer().encode(sentence)),
    "\nCompression Ratio: ",
    len(bytes(sentence, encoding="utf-8"))/len(CharacterTokenizer().encode(sentence))
)
print(
    "\nByte Tknz: \n", 
    ByteTokenizer().encode(sentence), 
    "\nlen: ", 
    len(ByteTokenizer().encode(sentence)),
    "\nCompression Ratio: ",
    len(bytes(sentence, encoding="utf-8"))/len(ByteTokenizer().encode(sentence))
)
```

```text
Character Tknz: 
 [20320, 22909, 33, 32, 73, 32, 76, 111, 118, 101, 32, 121, 111, 117, 126, 32, 127757] 
len:  17 
Compression Ratio:  1.411764705882353

Byte Tknz: 
 [228, 189, 160, 229, 165, 189, 33, 32, 73, 32, 76, 111, 118, 101, 32, 121, 111, 117, 126, 32, 240, 159, 140, 141] 
len:  24 
Compression Ratio:  1.0
```

### BPE (Byte Pair Encoding) Tokenizer

常见的 bytes 序列会被单个 token 表征（大家好），不常见的则被多个 token 表征（王羿珧）

```python
from dataclasses import dataclass
from collections import defaultdict
def merge(indices: list[int], pair: tuple[int, int], new_index: int) -> list[int]:  
    """Return `indices`, but with all instances of `pair` replaced with `new_index`."""
    new_indices = []  
    i = 0  
    while i < len(indices):
        if i + 1 < len(indices) and indices[i] == pair[0] and indices[i + 1] == pair[1]:
            new_indices.append(new_index)
            i += 2
        else:
            new_indices.append(indices[i])
            i += 1
    return new_indices

@dataclass(frozen=True)
class BPETokenizerParams:
    """All you need to specify a BPETokenizer."""
    vocab: dict[int, bytes]     # index -> bytes
    merges: dict[tuple[int, int], int]  # index1,index2 -> new_index
    
class BPETokenizer:
    """BPE tokenizer given a set of merges and a vocabulary."""
    def __init__(self, params: BPETokenizerParams):
        self.params = params
        
    def encode(self, string: str) -> list[int]:
        indices = list(map(int, string.encode("utf-8")))  
        # Note: this is a very slow implementation
        for pair, new_index in self.params.merges.items(): 
            indices = merge(indices, pair, new_index)  
        return indices
        
    def decode(self, indices: list[int]) -> str:
        bytes_list = list(map(self.params.vocab.get, indices))  
        string = b"".join(bytes_list).decode("utf-8")  
        return string

def count_adjacent_pairs(indices: list[int]) -> dict[tuple[int, int], int]:
    """Return a dictionary mapping each adjacent pair of tokens in `indices` to the number of times it occurs."""
    counts = defaultdict(int)
    for index1, index2 in zip(indices, indices[1:]):
        counts[(index1, index2)] += 1
    return counts

def train_bpe(string: str, num_merges: int) -> BPETokenizerParams:  
    indices = list(map(int, string.encode("utf-8")))  
    merges: dict[tuple[int, int], int] = {}  # index1, index2 => merged index
    vocab: dict[int, bytes] = {x: bytes([x]) for x in range(256)}  # index -> bytes
    for i in range(num_merges):
        # Count the number of occurrences of each pair of tokens
        counts = count_adjacent_pairs(indices)  
        # Find the most common pair
        pair = max(counts, key=counts.get)  
        # Merge that pair
        new_index = 256 + i  
        merges[pair] = new_index  
        vocab[new_index] = vocab[pair[0]] + vocab[pair[1]]  
        indices = merge(indices, pair, new_index)  
    
    return BPETokenizerParams(vocab=vocab, merges=merges)

string = "您好，我叫王羿珧。我来测试一下 Byte pair Encoding 会把这段话切分成多少个 token。为了测试得更充分一点，我将疯狂码字。我本科毕业于北航信息管理与信息系统专业，本科期间排名2/154，获得过国家奖学金（2次）、院级最高荣誉、以及 20+ 校级荣誉和奖学金。虽然出身经管学院但是对计算机一直兴趣浓厚，本科阶段主修课程包括C、Py、Java等程序设计课程；数学分析、高等代数、概率论与数理统计等北航最高难度数学课程；以及数据结构、计网、数据库、深度学习等计算机基础课，均取得优异成绩；课下也自学李沐的动手学深度学习和斯坦福 cs336（Language Modeling from Scratch）加强手搓深度学习和语言模型的能力，自认为有比较好的代码能力、数学基础、工程基础，并且对 LLM、RL 有基本的理解。"
bpe_tokenizer_params = train_bpe(string, 100)
indices = BPETokenizer(bpe_tokenizer_params).encode(string)
tokens = [
    bpe_tokenizer_params.vocab[index].decode("utf-8", errors="replace")
    for index in indices
]
print(tokens)
```

```text
['�', '�', '�', '好', '，我', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '。我', '�', '�', '测试', '一', '下', ' ', 'B', 'y', 't', 'e ', 'p', 'a', 'i', 'r', ' ', 'E', 'n', 'c', 'od', 'ing ', '�', '�', '�', '�', '�', '�', '�', '段', '�', '�', '�', '�', '分', '成', '�', '�', '�', '�', '�', '�', '�', ' ', 't', 'o', 'k', 'e', 'n', '。', '为', '�', '�', '测试', '得', '�', '���', '�', '分', '一�', '�', '�', '，我', '�', '�', '�', '�', '��', '�', '�', '码', '�', '�', '。我', '本科', '�', '�', '业', '�', '�', '�', '�航', '信�', '�', '��', '�', '��', '��', '�', '�', '信�', '�', '��', '�', '�', '�', '�', '�', '�', '业', '，', '本科', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '2', '/', '1', '5', '4', '，', '�', '�', '�', '得', '�', '�', '�', '�', '��', '�', '�', '�', '�', '学�', '�', '�', '�', '�', '2', '�', '�', '�', '�', '�', '、', '�', '�', '�', '�', '�', '�', '�', '�', '高', '�', '�', '�', '�', '�', '�', '、', '�', '�', '�', '�', ' ', '2', '0', '+', ' ', '�', '�', '��', '�', '�', '�', '�', '�', '�', '�', '��', '��', '�', '�', '学�', '�', '�', '。', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '学�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '计�', '�', '�', '�', '�', '一�', '���', '�', '�', '�', '�', '�', '�', '�', '�', '�', '，', '本科', '�', '�', '�', '段', '�', '�', '�', '�', '课程', '�', '�', '�', '�', '�', 'C', '、', 'P', 'y', '、', 'J', 'a', 'v', 'a', '等', '程', '�', '�', '�', '�', '�', '�', '课程', '；', '数学', '分', '�', '�', '�', '、', '高', '等', '�', '�', '数', '、', '�', '�', '�', '�', '�', '�', '�', '�', '�', '数', '�', '��', '�', '�', '计�', '�', '��', '�', '�航', '�', '�', '高', '�', '�', '�', '度', '数学', '课程', '；', '�', '�', '�', '�', '数', '�', '�', '�', '�', '�', '�', '�', '�', '、', '计�', '�', '�', '、', '数', '�', '�', '�', '�', '�', '、', '深度学习', '等', '计�', '�', '�', '�', '�', '基础', '课', '，', '�', '�', '�', '�', '�', '得', '�', '�', '�', '�', '�', '成', '�', '�', '；', '课', '下', '�', '�', '�', '�', '�', '学', '�', '�', '�', '�', '�', '的', '�', '�', '�', '�', '�', '�', '学', '深度学习', '�', '��', '�', '�', '�', '�', '�', '�', '�', '�', '�', ' ', 'c', 's', '3', '3', '6', '�', '�', 'L', 'a', 'ng', 'u', 'a', 'g', 'e ', 'M', 'od', 'e', 'l', 'ing ', 'f', 'r', 'o', 'm', ' ', 'S', 'c', 'r', 'a', 't', 'c', 'h', '�', '��', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '深度学习', '�', '��', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '�', '的', '�', '�', '��', '�', '�', '，', '�', '�', '�', '�', '�', '为', '�', '�', '�', '�', '�', '�', '�', '好', '的', '�', '�', '码', '�', '�', '��', '�', '�', '、', '数学', '基础', '、', '�', '�', '�', '程', '基础', '，', '�', '�', '�', '�', '�', '�', '�', '�', ' ', 'L', 'L', 'M', '、', 'R', 'L', ' ', '�', '��', '��', '本�', '��', '�', '��', '�', '�', '�', '。']
```

由于我的语料太短了，因此基于词频的 BPE 只能拼接出“深度学习”、“本科”、“课程”、“数学”、“基础”等有语义的 token。大部分 token 都是没有语义的字节。
